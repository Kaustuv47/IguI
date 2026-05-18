import 'dart:async';
import 'dart:io';
import 'dart:convert';
import '../../models/socket_config.dart';
import '../../models/socket_event.dart';

/// WebSocket client with automatic reconnection.
///
/// JSON config — direct URL form:
/// ```json
/// {
///   "id": "ws_feed",
///   "type": "websocket",
///   "url": "ws://192.168.1.10:8080/stream",
///   "reconnect": true,
///   "reconnectDelay": 3,
///   "autoStart": true
/// }
/// ```
///
/// JSON config — computed URL form:
/// ```json
/// {
///   "id": "wss_api",
///   "type": "websocket",
///   "host": "api.example.com",
///   "port": 443,
///   "path": "/ws/live",
///   "secure": true,
///   "headers": { "Authorization": "Bearer token123" }
/// }
/// ```
class WsClient {
  final SocketConfig config;
  final void Function(SocketEvent) onEvent;

  WebSocket? _ws;
  bool _stopped = false;
  Completer<void>? _done;

  WsClient({required this.config, required this.onEvent});

  String get id => config.id;

  /// Starts the connect-loop. Runs until [disconnect] is called.
  Future<void> connect() async {
    _stopped = false;

    while (!_stopped) {
      _done = Completer<void>();

      try {
        _emit(SocketEventType.connecting, detail: config.wsUrl);

        _ws = await WebSocket.connect(
          config.wsUrl,
          headers: config.wsHeaders.isNotEmpty ? config.wsHeaders : null,
          customClient: config.wsSkipCertVerify
              ? (HttpClient()..badCertificateCallback = (_, __, ___) => true)
              : null,
        );

        _emit(SocketEventType.connected, detail: config.wsUrl);

        _ws!.listen(
          (msg) {
            final text = msg is String
                ? msg
                : utf8.decode(msg as List<int>, allowMalformed: true);
            _emit(SocketEventType.message, message: text);
          },
          onError: (e) {
            _emit(SocketEventType.error, detail: e.toString());
            _complete();
          },
          onDone: _complete,
          cancelOnError: false,
        );

        await _done!.future;

      } catch (e) {
        _emit(SocketEventType.error, detail: e.toString());
        _complete();
      } finally {
        await _ws?.close();
        _ws = null;
      }

      if (_stopped || !config.reconnect) break;

      _emit(SocketEventType.reconnecting,
          detail: 'retrying in ${config.reconnectDelaySec}s');
      await Future.delayed(Duration(seconds: config.reconnectDelaySec));
    }

    _emit(SocketEventType.disconnected);
  }

  /// Send a UTF-8 string frame.
  void send(String data) => _ws?.add(data);

  /// Send a binary frame.
  void sendBytes(List<int> bytes) => _ws?.add(bytes);

  Future<void> disconnect() async {
    _stopped = true;
    _complete();
    await _ws?.close(WebSocketStatus.normalClosure);
  }

  void _complete() {
    if (_done?.isCompleted == false) _done!.complete();
  }

  void _emit(SocketEventType type, {String? message, String? detail}) {
    onEvent(SocketEvent(socketId: id, type: type, message: message, detail: detail));
  }
}
