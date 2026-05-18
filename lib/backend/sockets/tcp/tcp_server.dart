import 'dart:async';
import 'dart:io';
import 'dart:convert';
import '../../models/socket_config.dart';
import '../../models/socket_event.dart';

/// TCP server that accepts multiple clients.
///
/// JSON config:
/// ```json
/// {
///   "id": "my_tcp_server",
///   "type": "tcp",
///   "role": "server",
///   "port": 9090,
///   "bindAddress": "0.0.0.0",
///   "autoStart": true
/// }
/// ```
class TcpServer {
  final SocketConfig config;
  final void Function(SocketEvent) onEvent;

  ServerSocket? _server;
  final _clients = <String, Socket>{};

  TcpServer({required this.config, required this.onEvent});

  String get id => config.id;

  /// Binds the server and starts accepting connections.
  Future<void> start() async {
    try {
      _server = await ServerSocket.bind(
        config.bindInternetAddress,
        config.port,
        shared: true,
      );

      _emit(SocketEventType.connected,
          detail: 'listening on ${config.bindAddress}:${config.port}');

      _server!.listen(
        _handleClient,
        onError: (e) => _emit(SocketEventType.error, detail: e.toString()),
        onDone:  ()  => _emit(SocketEventType.stopped),
        cancelOnError: false,
      );
    } catch (e) {
      _emit(SocketEventType.error, detail: e.toString());
    }
  }

  void _handleClient(Socket client) {
    final addr = '${client.remoteAddress.address}:${client.remotePort}';
    _clients[addr] = client;
    _emit(SocketEventType.clientConnected, detail: addr);

    client.listen(
      (data) => _emit(
        SocketEventType.message,
        message: utf8.decode(data, allowMalformed: true),
        detail: addr,
      ),
      onError: (_) => _removeClient(addr, client),
      onDone:  ()  => _removeClient(addr, client),
      cancelOnError: false,
    );
  }

  void _removeClient(String addr, Socket client) {
    _clients.remove(addr);
    client.destroy();
    _emit(SocketEventType.clientDisconnected, detail: addr);
  }

  /// Send to every connected client.
  void broadcast(String data) {
    final bytes = utf8.encode(data);
    for (final client in _clients.values) {
      client.add(bytes);
    }
  }

  /// Send to a specific client by "host:port" key.
  void sendTo(String addr, String data) {
    _clients[addr]?.write(data);
  }

  /// Number of currently connected clients.
  int get clientCount => _clients.length;

  Future<void> stop() async {
    for (final c in _clients.values) {
      await c.close();
      c.destroy();
    }
    _clients.clear();
    await _server?.close();
    _server = null;
    _emit(SocketEventType.stopped);
  }

  void _emit(SocketEventType type, {String? message, String? detail}) {
    onEvent(SocketEvent(socketId: id, type: type, message: message, detail: detail));
  }
}
