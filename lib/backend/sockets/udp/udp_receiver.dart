import 'dart:async';
import 'dart:io';
import 'dart:convert';
import '../../models/socket_config.dart';
import '../../models/socket_event.dart';

/// UDP unicast receiver.
///
/// JSON config:
/// ```json
/// {
///   "id": "udp_rx",
///   "type": "udp",
///   "role": "receiver",
///   "port": 5000,
///   "bindAddress": "0.0.0.0",
///   "autoStart": true
/// }
/// ```
class UdpReceiver {
  final SocketConfig config;
  final void Function(SocketEvent) onEvent;

  RawDatagramSocket? _socket;

  UdpReceiver({required this.config, required this.onEvent});

  String get id => config.id;

  Future<void> start() async {
    try {
      _socket = await RawDatagramSocket.bind(
        config.bindInternetAddress,
        config.port,
        reuseAddress: true,
        reusePort: true,
      );

      _emit(SocketEventType.connected,
          detail: 'listening on ${config.bindAddress}:${config.port}');

      _socket!.listen(
        (event) {
          if (event != RawSocketEvent.read) return;
          final dg = _socket?.receive();
          if (dg == null) return;
          _emit(
            SocketEventType.message,
            message: utf8.decode(dg.data, allowMalformed: true),
            detail: '${dg.address.address}:${dg.port}',
          );
        },
        onError: (e) => _emit(SocketEventType.error, detail: e.toString()),
        onDone:  ()  => _emit(SocketEventType.stopped),
        cancelOnError: false,
      );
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
