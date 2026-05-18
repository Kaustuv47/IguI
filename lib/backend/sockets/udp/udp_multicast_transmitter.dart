import 'dart:async';
import 'dart:io';
import 'dart:convert';
import '../../models/socket_config.dart';
import '../../models/socket_event.dart';

/// UDP multicast transmitter.
///
/// Sends datagrams to an IP multicast group. Valid group ranges:
///   IPv4: 224.0.0.0 – 239.255.255.255
///   IPv6: ff00::/8
///
/// JSON config:
/// ```json
/// {
///   "id": "mcast_tx",
///   "type": "udp",
///   "role": "multicastTransmitter",
///   "multicastGroup": "239.255.0.1",
///   "port": 5001,
///   "interface": "0.0.0.0",
///   "ttl": 1,
///   "multicastLoopback": false,
///   "autoStart": true
/// }
/// ```
class UdpMulticastTransmitter {
  final SocketConfig config;
  final void Function(SocketEvent) onEvent;

  RawDatagramSocket? _socket;
  late final InternetAddress _group;

  UdpMulticastTransmitter({required this.config, required this.onEvent});

  String get id => config.id;

  Future<void> start() async {
    try {
      _group = InternetAddress(config.multicastGroup);

      _socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        0,
        reuseAddress: true,
      );

      _socket!.multicastHops      = config.ttl;
      _socket!.multicastLoopback  = config.multicastLoopback;

      // Optionally pin outgoing interface
      if (config.multicastInterface != '0.0.0.0') {
        _socket!.multicastInterface = NetworkInterface.list().then(
          (ifaces) => ifaces.firstWhere(
            (i) => i.addresses.any((a) => a.address == config.multicastInterface),
            orElse: () => ifaces.first,
          ),
        ) as NetworkInterface?;
      }

      _emit(SocketEventType.connected,
          detail: 'multicast → ${config.multicastGroup}:${config.port}  TTL=${config.ttl}');
    } catch (e) {
      _emit(SocketEventType.error, detail: e.toString());
    }
  }

  /// Send a UTF-8 string to the multicast group.
  void send(String data) => sendBytes(utf8.encode(data));

  /// Send raw bytes to the multicast group.
  void sendBytes(List<int> bytes) {
    if (_socket == null) return;
    try {
      _socket!.send(bytes, _group, config.port);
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
