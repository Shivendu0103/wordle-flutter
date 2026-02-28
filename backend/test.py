import asyncio
import websockets
import json

async def test_match():
    uri = "ws://127.0.0.1:8000/ws/duel"
    
    # Player 1 creates room
    async with websockets.connect(uri) as p1:
        await p1.send(json.dumps({"intent": "create"}))
        p1_resp = await p1.recv()
        print(f"P1 received: {p1_resp}")
        room_code = json.loads(p1_resp)["room_code"]
        
        # Player 2 joins room
        async with websockets.connect(uri) as p2:
            await p2.send(json.dumps({"intent": "join", "room_code": room_code}))
            
            # Wait for messages
            p1_match = await asyncio.wait_for(p1.recv(), timeout=2.0)
            print(f"P1 MATCH: {p1_match}")
            
            p2_match = await asyncio.wait_for(p2.recv(), timeout=2.0)
            print(f"P2 MATCH: {p2_match}")

if __name__ == "__main__":
    asyncio.run(test_match())
