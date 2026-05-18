import 'dart:async';
import 'dart:io';
import 'dart:convert';
import '../../models/socket_config.dart';
import '../../models/socket_event.dart';

/// TCP client with automatic reconnection.
///
/// JSON config:
/// ```json
/// {
///   "id": "my_tcp_client",
///   "type": "tcp",
///   "role": "client",
///   "host": "192.168.1.10",
///   "port": 8080,
///   "autoStart": true,
///   "reconnect": true,
///   "reconnectDelay": 3
/// }
/// ```
class TcpClient {
  final SocketConfig config;
  final void Function(SocketEvent) onEvent;

  Socket? _socket;
  bool _stopped = false;
  Completer<void>? _socketDone;

  TcpClient({required this.config, required this.onEvent});

  String get id => config.id;

  /// Starts the connect-loop. Runs until [disconnect] is called.
  Future<void> connect() async {
    _stopped = false;

    while (!_stopped) {
      _socketDone = Completer<void>();

      try {
        _emit(SocketEventType.connecting);

        _socket = await Socket.connect(
          config.host,
          config.port,
          timeout: const Duration(seconds: 10),
        );

        _emit(SocketEventType.connected);

        _socket!.listen(
          (data) => _emit(
            SocketEventType.message,
            message: utf8.decode(data, allowMalformed: true),
            detail: '${config.host}:${config.port}',
          ),
          onError: (_) => _complete(),
          onDone:  ()  => _complete(),
          cancelOnError: false,
        );

        await _socketDone!.future;

      } catch (e) {
        _emit(SocketEventType.error, detail: e.toString());
        _complete();
      } finally {
        await _socket?.close();
        _socket = null;
      }

      if (_stopped || !config.reconnect) break;

      _emit(SocketEventType.reconnecting,
          detail: 'retrying in ${config.reconnectDelaySec}s');
      await Future.delayed(Duration(seconds: config.reconnectDelaySec));
    }

    _emit(SocketEventType.disconnected);
  }

  /// Send a UTF-8 string to the server.
  void send(String data) => _socket?.write(data);

  /// Send raw bytes to the server.
  void sendBytes(List<int> bytes) => _socket?.add(bytes);

  Future<void> disconnect() async {
    _stopped = true;
    _complete();
    await _socket?.close();
  }

  void _complete() {
    if (_socketDone?.isCompleted == false) _socketDone!.complete();
  }

  void _emit(SocketEventType type, {String? message, String? detail}) {
    onEvent(SocketEvent(socketId: id, type: type, message: message, detail: detail));
  }
}
