import 'dart:async';
import 'dart:io';
import 'dart:convert';
import '../../models/socket_config.dart';
import '../../models/socket_event.dart';

/// UDP unicast transmitter.
///
/// JSON config:
/// ```json
/// {
///   "id": "udp_tx",
///   "type": "udp",
///   "role": "transmitter",
///   "host": "192.168.1.100",
///   "port": 5000,
///   "broadcast": false,
///   "ttl": 1,
///   "autoStart": true
/// }
/// ```
/// Set `"broadcast": true` and `"host": "255.255.255.255"` for IPv4 broadcast.
class UdpTransmitter {
  final SocketConfig config;
  final void Function(SocketEvent) onEvent;

  RawDatagramSocket? _socket;
  late final InternetAddress _target;

  UdpTransmitter({required this.config, required this.onEvent});

  String get id => config.id;

  Future<void> start() async {
    try {
      _target = InternetAddress(config.host);
      _socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        0,                          // ephemeral source port
        reuseAddress: true,
        ttl: config.ttl,
      );
      _socket!.broadcastEnabled = config.broadcast;
      _emit(SocketEventType.connected,
          detail: 'ready → ${config.host}:${config.port}');
    } catch (e) {
      _emit(SocketEventType.error, detail: e.toString());
    }
  }

  /// Send a UTF-8 string datagram.
  void send(String data) => sendBytes(utf8.encode(data));

  /// Send raw bytes as a datagram.
  void sendBytes(List<int> bytes) {
    if (_socket == null) return;
    try {
      _socket!.send(bytes, _target, config.port);
    } catch (e) {
      _emit(SocketEventType.error, detail: e.toString());
    }
  }

  Future<void> stop() async {
    _socket?.close();
    _socket = null;
    _emit(SocketEventType.stopped);
  }

  void _emit(SocketEventType type, {String? message, String? detail}) {
    onEvent(SocketEvent(socketId: id, type: type, message: message, detail: detail));
  }
}
