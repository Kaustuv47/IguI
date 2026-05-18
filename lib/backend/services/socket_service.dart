import 'dart:async';
import '../models/socket_config.dart';
import '../models/socket_event.dart';
import '../sockets/tcp/tcp_client.dart';
import '../sockets/tcp/tcp_server.dart';
import '../sockets/udp/udp_transmitter.dart';
import '../sockets/udp/udp_receiver.dart';
import '../sockets/udp/udp_multicast_transmitter.dart';
import '../sockets/udp/udp_multicast_receiver.dart';
import '../sockets/websocket/ws_client.dart';

/// Manages all sockets declared in a JSON app's `"sockets"` array.
///
/// Supported types: `tcp` · `udp` · `websocket`
///
/// All events flow through [events]. Use [send] / [sendBytes] by socket id.
class SocketService {
  final List<SocketConfig> _configs;

  final _events = StreamController<SocketEvent>.broadcast();
  Stream<SocketEvent> get events => _events.stream;

  // Typed handles — keyed by config id
  final _tcpClients = <String, TcpClient>{};
  final _tcpServers = <String, TcpServer>{};
  final _udpTx      = <String, UdpTransmitter>{};
  final _udpRx      = <String, UdpReceiver>{};
  final _mcastTx    = <String, UdpMulticastTransmitter>{};
  final _mcastRx    = <String, UdpMulticastReceiver>{};
  final _wsClients  = <String, WsClient>{};

  SocketService._(this._configs);

  factory SocketService.fromJson(dynamic json) {
    final list    = (json as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
    final configs = list.map(SocketConfig.fromJson).toList();
    return SocketService._(configs);
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  Future<void> startAll() async {
    for (final c in _configs) {
      if (c.autoStart) await _start(c);
    }
  }

  Future<void> startById(String id) async {
    final c = _configs.firstWhere((c) => c.id == id,
        orElse: () => throw StateError('No socket with id "$id"'));
    await _start(c);
  }

  Future<void> _start(SocketConfig c) async {
    void emit(SocketEvent e) => _events.add(e);

    switch (c.type) {
      case SocketType.tcp:
        switch (c.role) {
          case SocketRole.client:
            final client = TcpClient(config: c, onEvent: emit);
            _tcpClients[c.id] = client;
            unawaited(client.connect());
          case SocketRole.server:
            final server = TcpServer(config: c, onEvent: emit);
            _tcpServers[c.id] = server;
            await server.start();
          default: break;
        }

      case SocketType.udp:
        switch (c.role) {
          case SocketRole.transmitter:
            final tx = UdpTransmitter(config: c, onEvent: emit);
            _udpTx[c.id] = tx;
            await tx.start();
          case SocketRole.receiver:
            final rx = UdpReceiver(config: c, onEvent: emit);
            _udpRx[c.id] = rx;
            await rx.start();
          case SocketRole.multicastTransmitter:
            final tx = UdpMulticastTransmitter(config: c, onEvent: emit);
            _mcastTx[c.id] = tx;
            await tx.start();
          case SocketRole.multicastReceiver:
            final rx = UdpMulticastReceiver(config: c, onEvent: emit);
            _mcastRx[c.id] = rx;
            await rx.start();
          default: break;
        }

      case SocketType.websocket:
        final ws = WsClient(config: c, onEvent: emit);
        _wsClients[c.id] = ws;
        unawaited(ws.connect());
    }
  }

  // ── Send ───────────────────────────────────────────────────────────────────

  /// Send a string to any writable socket by id.
  void send(String id, String data) {
    if (_tcpClients.containsKey(id)) { _tcpClients[id]!.send(data);      return; }
    if (_tcpServers.containsKey(id)) { _tcpServers[id]!.broadcast(data); return; }
    if (_udpTx.containsKey(id))      { _udpTx[id]!.send(data);           return; }
    if (_mcastTx.containsKey(id))    { _mcastTx[id]!.send(data);         return; }
    if (_wsClients.containsKey(id))  { _wsClients[id]!.send(data); }
  }

  /// Send raw bytes to any writable socket by id.
  void sendBytes(String id, List<int> bytes) {
    if (_tcpClients.containsKey(id)) { _tcpClients[id]!.sendBytes(bytes); return; }
    if (_udpTx.containsKey(id))      { _udpTx[id]!.sendBytes(bytes);      return; }
    if (_mcastTx.containsKey(id))    { _mcastTx[id]!.sendBytes(bytes);    return; }
    if (_wsClients.containsKey(id))  { _wsClients[id]!.sendBytes(bytes); }
  }

  /// Send to a specific client connected to a TCP server socket.
  void sendToClient(String serverId, String addr, String data) {
    _tcpServers[serverId]?.sendTo(addr, data);
  }

  // ── Introspection ──────────────────────────────────────────────────────────

  int tcpClientCount(String serverId) =>
      _tcpServers[serverId]?.clientCount ?? 0;

  // ── Teardown ───────────────────────────────────────────────────────────────

  Future<void> stopAll() async {
    await Future.wait([
      ..._tcpClients.values.map((c) => c.disconnect()),
      ..._tcpServers.values.map((s) => s.stop()),
      ..._udpTx.values.map((t) => t.stop()),
      ..._udpRx.values.map((r) => r.stop()),
      ..._mcastTx.values.map((t) => t.stop()),
      ..._mcastRx.values.map((r) => r.stop()),
      ..._wsClients.values.map((w) => w.disconnect()),
    ]);
    _tcpClients.clear();
    _tcpServers.clear();
    _udpTx.clear();
    _udpRx.clear();
    _mcastTx.clear();
    _mcastRx.clear();
    _wsClients.clear();
  }

  void dispose() {
    stopAll();
    _events.close();
  }
}
