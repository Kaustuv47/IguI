import 'dart:async';
import 'dart:convert';

import '../models/socket_event.dart';
import 'state_store.dart';

/// Applies `"bind"` rules from sockets and HTTP entries to [StateStore].
///
/// Accepts a pre-merged [Stream<SocketEvent>] so it handles socket events,
/// WebSocket events, and HTTP response events identically.
///
/// Bind config is built from [allJson] — the combined list of entries from
/// both `"sockets"` and `"http"` JSON arrays. Any entry with `"id"` + `"bind"` keys
/// is registered; type (tcp/udp/websocket/http) does not matter here.
///
/// Supported bind keys:
/// ```
/// onMessage      — data / HTTP 2xx response
/// onConnect      — socket ready / HTTP request fired (connecting event)
/// onDisconnect   — TCP client lost connection
/// onReconnecting — TCP / WS client waiting before retry
/// onError        — network error or non-2xx HTTP status
/// onClientConnect    — TCP server: new client accepted
/// onClientDisconnect — TCP server: client dropped
/// ```
///
/// Bind forms:
/// - `"onMessage": "var_name"` — write raw message string
/// - `"onMessage": { "parse": "json", "map": { "state_var": "json_field" } }` — extract fields
/// - `"onMessage": { "write": "var", "prefix": "…", "suffix": "…" }` — formatted write
/// - `"onConnect": { "k": "v", … }` — fixed values on event
class BindingProcessor {
  final Map<String, Map<String, dynamic>> _binds = {};
  final StateStore _store;
  late final StreamSubscription<SocketEvent> _sub;

  BindingProcessor({
    required List<dynamic> allJson,
    required StateStore store,
    required Stream<SocketEvent> events,
  }) : _store = store {
    for (final entry in allJson) {
      final m    = entry as Map<String, dynamic>;
      final id   = m['id']   as String?;
      final bind = m['bind'] as Map<String, dynamic>?;
      if (id != null && bind != null) _binds[id] = bind;
    }
    _sub = events.listen(_handle);
  }

  void _handle(SocketEvent event) {
    final bind = _binds[event.socketId];
    if (bind == null) return;

    switch (event.type) {
      case SocketEventType.message:
        _applyMessage(bind['onMessage'], event.message);
      case SocketEventType.connected:
      case SocketEventType.connecting:       // HTTP fires "connecting" before each request
        _applyFixed(bind['onConnect']);
      case SocketEventType.disconnected:
        _applyFixed(bind['onDisconnect']);
      case SocketEventType.reconnecting:
        _applyFixed(bind['onReconnecting']);
      case SocketEventType.error:
        _applyFixed(bind['onError']);
      case SocketEventType.clientConnected:
        _applyFixed(bind['onClientConnect']);
      case SocketEventType.clientDisconnected:
        _applyFixed(bind['onClientDisconnect']);
      default:
        break;
    }
  }

  void _applyMessage(dynamic rule, String? message) {
    if (rule == null || message == null) return;

    // Form A — raw string write
    if (rule is String) { _store.set(rule, message); return; }
    if (rule is! Map<String, dynamic>) return;

    // Form C — JSON parse + field extraction
    if (rule['parse'] == 'json') {
      try {
        final parsed = jsonDecode(message);
        if (parsed is! Map<String, dynamic>) return;
        final map = rule['map'] as Map<String, dynamic>?;
        if (map == null) return;
        final updates = <String, dynamic>{};
        for (final e in map.entries) {
          final jsonField = e.value as String;
          if (parsed.containsKey(jsonField)) {
            updates[e.key] = parsed[jsonField]?.toString() ?? '';
          }
        }
        _store.setAll(updates);
      } catch (_) {}
      return;
    }

    // Form D — prefix/suffix template
    final writeVar = rule['write'] as String?;
    if (writeVar != null) {
      final prefix = rule['prefix'] as String? ?? '';
      final suffix = rule['suffix'] as String? ?? '';
      _store.set(writeVar, '$prefix$message$suffix');
    }
  }

  void _applyFixed(dynamic rule) {
    if (rule is Map<String, dynamic>) _store.setAll(rule);
  }

  void dispose() => _sub.cancel();
}
