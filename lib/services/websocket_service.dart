import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/status.dart' as status;

// Use the Host Machine's Local LAN IP for Physical Devices
const String _wsUrl = 'ws://192.168.1.7:8000/ws/duel';

class WebSocketService {
  WebSocketChannel? _channel;
  bool _isConnected = false;

  Stream<dynamic>? get stream => _channel?.stream;
  bool get isConnected => _isConnected;

  void connect({String intent = 'random', String? roomCode}) {
    if (_isConnected) return;
    try {
      _channel = IOWebSocketChannel.connect(
        Uri.parse(_wsUrl),
        pingInterval: const Duration(seconds: 4),
      );
      _isConnected = true;
      
      // Send initial configuration based on intent
      final initData = {
        'intent': intent,
        if (roomCode != null) 'room_code': roomCode,
      };
      sendJson(initData);
      
    } catch (e) {
      _isConnected = false;
      print('WebSocket connection error: $e');
    }
  }

  void sendJson(Map<String, dynamic> data) {
    if (_isConnected && _channel != null) {
      _channel!.sink.add(jsonEncode(data));
    }
  }

  void disconnect() {
    if (_isConnected && _channel != null) {
      _channel!.sink.close(status.goingAway);
      _isConnected = false;
      _channel = null;
    }
  }
}

final webSocketProvider = Provider<WebSocketService>((ref) {
  final service = WebSocketService();
  ref.onDispose(() {
    service.disconnect();
  });
  return service;
});
