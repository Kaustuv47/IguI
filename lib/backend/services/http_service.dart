import 'dart:async';
import '../models/socket_event.dart';
import '../http/http_config.dart';
import '../http/http_poller.dart';

/// Manages all HTTP endpoints declared in the top-level `"http"` JSON array.
///
/// ```json
/// "http": [
///   {
///     "id":      "sensor_api",
///     "method":  "GET",
///     "url":     "http://192.168.1.10/status",
///     "interval": 5,
///     "bind": {
///       "onMessage": { "parse": "json", "map": { "cpu": "cpu_load" } },
///       "onError":   { "status": "fetch error" }
///     }
///   },
///   {
///     "id":      "submit",
///     "method":  "POST",
///     "url":     "http://192.168.1.10/data",
///     "headers": { "Content-Type": "application/json" },
///     "body":    { "source": "igui" },
///     "autoStart": false
///   }
/// ]
/// ```
///
/// Events flow through [events] using the same [SocketEvent] model as sockets,
/// so [BindingProcessor] handles them identically.
class HttpService {
  final List<HttpConfig> _configs;
  final _events   = StreamController<SocketEvent>.broadcast();
  final _pollers  = <String, HttpPoller>{};

  Stream<SocketEvent> get events => _events.stream;

  HttpService._(this._configs);

  factory HttpService.fromJson(List<dynamic> json) {
    final configs = json
        .cast<Map<String, dynamic>>()
        .map(HttpConfig.fromJson)
        .toList();

    return HttpService._(configs);
  }

  Future<void> startAll() async {
    for (final c in _configs) {
      if (c.autoStart) await _start(c);
    }
  }

  Future<void> startById(String id) async {
    final c = _configs.firstWhere((c) => c.id == id,
        orElse: () => throw StateError('No HTTP entry with id "$id"'));
    await _start(c);
  }

  Future<void> _start(HttpConfig c) async {
    final poller = HttpPoller(
      config:  c,
      onEvent: _events.add,
    );
    _pollers[c.id] = poller;
    await poller.start();
  }

  void stopAll() {
    for (final p in _pollers.values) { p.stop(); }
    _pollers.clear();
  }

  void dispose() {
    stopAll();
    _events.close();
  }
}
