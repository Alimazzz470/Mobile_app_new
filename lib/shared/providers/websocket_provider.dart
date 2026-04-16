import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:socket_io_client/socket_io_client.dart';

import '../../features/chat/providers/chat_provider.dart';
import '../../features/chat/providers/messages_provider.dart';
import '../../network/api_config.dart';
import '../../network/models/chat/chat_details_model.dart';
import '../../network/models/chat/chat_message_model.dart';
import '../../network/network.dart';

final webSocketProvider = Provider.autoDispose<WebSocketProvider>((ref) {
  final val = _SocketIOProviderImpl(ref);
  ref.onDispose(val.closeConnection);

  return val;
});

abstract class WebSocketProvider {
  Future<void> connect();
  Future<void> closeConnection();
  void emit(String action, dynamic message);
}

class _SocketIOProviderImpl implements WebSocketProvider {
  io.Socket? _socket;

  final Ref ref;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectDelay = 60; // seconds

  _SocketIOProviderImpl(this.ref) {
    connect();
  }

  @override
  Future<void> connect() async {
    try {
      var token = await _getAccessToken();
      if (token == null || _socket?.connected == true) return;

      _socket?.dispose();
      _socket = io.io(
        SOCKET_URL,
        OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setAuth({'token': token})
            .enableReconnection()
            .setReconnectionAttempts(10)
            .setReconnectionDelay(1000)
            .setReconnectionDelayMax(10000)
            .build(),
      );

      _socket?.onConnect((_) {
        _reconnectAttempts = 0;
        if (kDebugMode) debugPrint('Web Socket: Connected');
      });
      _socket?.onDisconnect((_) {
        if (kDebugMode) debugPrint('Web Socket: Disconnected');
        _scheduleReconnect();
      });
      _socket?.onConnectError((err) {
        if (kDebugMode) debugPrint('Web Socket: $err');
        _scheduleReconnect();
      });

      _socket?.connect();
      _registerListeners();
    } catch (e, _) {
      debugPrint(e.toString());
      _scheduleReconnect();
    }
  }

  /// Infinite reconnection with capped exponential backoff (max 60s).
  void _scheduleReconnect() {
    _reconnectTimer?.cancel();

    // Exponential backoff: 1, 2, 4, 8, 16, 30, 60, 60, ...
    final delay = _reconnectAttempts < 5
        ? 1 << _reconnectAttempts // 1, 2, 4, 8, 16
        : _maxReconnectDelay; // capped at 60s
    _reconnectAttempts++;

    _reconnectTimer = Timer(Duration(seconds: delay), () {
      if (kDebugMode) {
        debugPrint(
            'Web Socket: Reconnecting after ${delay}s (attempt $_reconnectAttempts)');
      }
      connect();
    });
  }

  Future<String?> _getAccessToken() async {
    try {
      var token = await ref.read(tokenDataSource).get();
      return token.accessToken;
    } catch (_) {
      return null;
    }
  }

  void _registerListeners() {
    _socket?.on('message', (data) {
      var chatId = data["chatId"] ?? "";
      var message = ChatMessageModel.tryParse(data);

      if (ref.exists(chatMessagesProvider(chatId))) {
        ref
            .read(chatMessagesProvider(chatId).notifier)
            .tryUpdateMessage(message);
      }

      if (ref.exists(chatListProvider)) {
        ref
            .read(chatListProvider.notifier)
            .tryUpdateLastMessage(chatId, message);
      }
    });

    _socket?.on('chat', (data) {
      var chat = ChatDetailsModel.tryParse(data);

      ref.invalidate(unreadCountProvider);

      if (ref.exists(chatListProvider)) {
        ref.read(chatListProvider.notifier).upateChatDetails(chat);
      }
    });
  }

  @override
  void emit(String action, dynamic message) {
    var socket = _socket;
    if (socket != null) {
      // Check if connected and emit
      if (socket.connected) {
        socket.emit(action, message);
        ref.invalidate(unreadCountProvider);
      } else {
        // Try to reconnect and emit again
        socket.io
          ..disconnect()
          ..connect();
        socket.once("connect", (_) {
          socket.emit(action, message);
        });
      }
    }
  }

  @override
  Future<void> closeConnection() async {
    _socket?.dispose();
    _socket = null;
  }
}
