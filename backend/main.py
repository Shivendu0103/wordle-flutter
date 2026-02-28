import json
import random
import uuid
from typing import Dict, List, Optional
from fastapi import FastAPI, WebSocket, WebSocketDisconnect

app = FastAPI()

TARGET_WORDS = ["APPLE", "TRAIN", "HOUSE", "MOUSE", "SNAKE", "CRANE", "GHOST", "BLADE", "MAGIC", "SWORD"]

class Room:
    def __init__(self, room_id: str, player1: WebSocket, player2: WebSocket):
        self.room_id = room_id
        self.player1 = player1
        self.player2 = player2
        self.target_word = random.choice(TARGET_WORDS)

    async def broadcast(self, message: dict):
        text = json.dumps(message)
        await self.player1.send_text(text)
        await self.player2.send_text(text)

    def get_opponent(self, player: WebSocket) -> WebSocket:
        return self.player2 if player == self.player1 else self.player1

class ConnectionManager:
    def __init__(self):
        self.waiting_players: List[WebSocket] = []
        self.rooms: Dict[str, Room] = {}
        self.socket_to_room: Dict[WebSocket, Room] = {}

    async def connect_random(self, websocket: WebSocket):
        self.waiting_players.append(websocket)
        await self.try_matchmaking()

    async def create_room(self, websocket: WebSocket) -> str:
        room_id = self._generate_room_code()
        # Keep trying if collision
        while room_id in self.rooms:
            room_id = self._generate_room_code()
            
        room = Room(room_id, websocket, websocket) # temp p2 for now
        self.rooms[room_id] = room
        self.socket_to_room[websocket] = room
        
        await websocket.send_text(json.dumps({
            "type": "room_created",
            "room_code": room_id
        }))
        return room_id

    async def join_room(self, websocket: WebSocket, room_id: str):
        room = self.rooms.get(room_id)
        if room and room.player1 == room.player2: # Room is open
            room.player2 = websocket
            self.socket_to_room[websocket] = room
            
            # Notify players
            await room.player1.send_text(json.dumps({
                "type": "match_found",
                "role": "player1",
                "target_word": room.target_word
            }))
            await room.player2.send_text(json.dumps({
                "type": "match_found",
                "role": "player2",
                "target_word": room.target_word
            }))
        else:
            await websocket.send_text(json.dumps({"type": "error", "message": "Room not found or full"}))
            await websocket.close()

    def _generate_room_code(self) -> str:
        chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return "".join(random.choices(chars, k=5))

    async def try_matchmaking(self):
        if len(self.waiting_players) >= 2:
            p1 = self.waiting_players.pop(0)
            p2 = self.waiting_players.pop(0)
            room_id = str(uuid.uuid4())
            room = Room(room_id, p1, p2)
            self.rooms[room_id] = room
            self.socket_to_room[p1] = room
            self.socket_to_room[p2] = room
            
            # Notify players
            await p1.send_text(json.dumps({
                "type": "match_found",
                "role": "player1",
                "target_word": room.target_word
            }))
            await p2.send_text(json.dumps({
                "type": "match_found",
                "role": "player2",
                "target_word": room.target_word
            }))

    def disconnect(self, websocket: WebSocket):
        if websocket in self.waiting_players:
            self.waiting_players.remove(websocket)
        if websocket in self.socket_to_room:
            room = self.socket_to_room[websocket]
            opponent = room.get_opponent(websocket)
            
            if room.room_id in self.rooms:
                 del self.rooms[room.room_id]
                 
            if opponent in self.socket_to_room:
                del self.socket_to_room[opponent]
            del self.socket_to_room[websocket]
            return opponent
        return None

manager = ConnectionManager()

@app.websocket("/ws/duel")
async def websocket_endpoint(websocket: WebSocket):
    # Wait for initial configuration message
    try:
        await websocket.accept()
        init_data = await websocket.receive_text()
        print(f"Received init_data: {init_data}")
        init_msg = json.loads(init_data)
        intent = init_msg.get("intent", "random")
        print(f"Parsed intent: {intent}")
        
        if intent == "create":
             room_id = await manager.create_room(websocket)
             print(f"Created room: {room_id}")
        elif intent == "join":
             room_code = init_msg.get("room_code", "")
             print(f"Joining room: {room_code}")
             await manager.join_room(websocket, room_code)
        else: # random
             manager.waiting_players.append(websocket)
             await manager.try_matchmaking()
             
        while True:
            data = await websocket.receive_text()
            message = json.loads(data)
            
            # Simple routing: send any incoming state update to the opponent
            room = manager.socket_to_room.get(websocket)
            if room and room.player1 != room.player2: # Ensure both are connected
                opponent = room.get_opponent(websocket)
                await opponent.send_text(json.dumps({
                    "type": "opponent_update",
                    "data": message
                }))
    except WebSocketDisconnect:
        opponent = manager.disconnect(websocket)
        if opponent:
            try:
                await opponent.send_text(json.dumps({
                    "type": "opponent_disconnected"
                }))
            except Exception:
                pass
    except Exception as e:
        print(f"Error: {e}")
        manager.disconnect(websocket)
