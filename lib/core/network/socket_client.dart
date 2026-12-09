import 'dart:async';

import 'package:our_memoirs_codebase/core/config/app_config.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketClient {
  SocketClient._();
  static final SocketClient instance = SocketClient._();

  io.Socket? _socket;
  Completer<String>? _connectCompleter;
  String _receivedSocketId = '';

  String get socketId =>
      _receivedSocketId.isNotEmpty ? _receivedSocketId : (_socket?.id ?? '');

  bool get isConnected => (_socket?.connected ?? false) && socketId.isNotEmpty;

  void connect({
    String url = AppConfig.socketUrl,
    String wsAuthenticator = AppConfig.wsAuthenticator,
  }) {
    if (_socket != null) {
      if (!_socket!.connected) {
        _socket!.connect();
      }
      return;
    }

    _socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setExtraHeaders({'authorization': wsAuthenticator})
          .enableAutoConnect()
          .enableReconnection()
          .build(),
    );

    _socket!.on('socketId', (data) {
      final id = data?.toString() ?? (_socket?.id ?? '');
      if (id.isNotEmpty) {
        _receivedSocketId = id;
        if (_connectCompleter != null && !_connectCompleter!.isCompleted) {
          _connectCompleter!.complete(id);
        }
      }
    });

    _socket!.onConnect((_) {
      final id = _socket?.id ?? _receivedSocketId;
      if (id.isNotEmpty &&
          _connectCompleter != null &&
          !_connectCompleter!.isCompleted) {
        _connectCompleter!.complete(id);
      }
    });

    _socket!.onConnectError((err) {
      if (_connectCompleter != null && !_connectCompleter!.isCompleted) {
        _connectCompleter!.completeError(err ?? 'Socket connect error');
      }
    });

    _socket!.onDisconnect((_) {
      _receivedSocketId = '';
    });
  }

  void on(String event, void Function(dynamic) handler) {
    _socket?.on(event, handler);
  }

  void off(String event) {
    _socket?.off(event);
  }

  Future<String> ensureConnected({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    connect();
    if (isConnected) return socketId;

    _connectCompleter ??= Completer<String>();
    try {
      return await _connectCompleter!.future.timeout(timeout);
    } finally {
      _connectCompleter = null;
    }
  }

  void dispose() {
    _socket?.dispose();
    _socket = null;
    _receivedSocketId = '';
    _connectCompleter = null;
  }
}
