import 'dart:async';
import 'dart:io';
import 'dart:convert';
import '../../models/socket_config.dart';
import '../../models/socket_event.dart';

/// UDP multicast receiver.
///
/// Joins an IP multicast group and receives datagrams.
///
/// JSON config:
/// ```json
/// {
///   "id": "mcast_rx",
///   "type": "udp",
///   "role": "multicastReceiver",
///   "multicastGroup": "239.255.0.1",
///   "port": 5001,
///   "interface": "0.0.0.0",
///   "multicastLoopback": false,
///   "autoStart": true
/// }
/// ```
class UdpMulticastReceiver {
  final SocketConfig config;
  final void Function(SocketEvent) onEvent;

  RawDatagramSocket? _socket;

  UdpMulticastReceiver({required this.config, required this.onEvent});

  String get id => config.id;

  Future<void> start() async {
    try {
      final group = InternetAddress(config.multicastGroup);

      // Bind to INADDR_ANY on the group port so datagrams reach us.
      // reuseAddress + reusePort lets multiple receivers share the port.
      _socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        config.port,
        reuseAddress: true,
        reusePort:    true,
      );

      _socket!.multicastLoopback = config.multicastLoopback;

      // Join the multicast group (optionally on a specific interface)
      NetworkInterface? iface;
      if (config.multicastInterface != '0.0.0.0') {
        final all = await NetworkInterface.list();
        try {
          iface = all.firstWhere(
            (i) => i.addresses.any((a) => a.address == config.multicastInterface),
          );
        } catch (_) {}
      }
      _socket!.joinMulticast(group, iface);

      _emit(SocketEventType.connected,
          detail: 'joined ${config.multicastGroup}:${config.port}');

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
    if (_socket != null) {
      try {
        _socket!.leaveMulticast(InternetAddress(config.multicastGroup));
      } catch (_) {}
      _socket!.close();
      _socket = null;
    }
    _emit(SocketEventType.stopped);
  }

  void _emit(SocketEventType type, {String? message, String? detail}) {
    onEvent(SocketEvent(socketId: id, type: type, message: message, detail: detail));
  }
}
