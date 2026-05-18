import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/socket_event.dart';
import 'http_config.dart';

/// Fires HTTP requests and emits [SocketEvent]s on the same event model as sockets.
///
/// Event mapping:
///   `connecting`  — request about to fire
///   `message`     — 2xx response body (string)
///   `error`       — network failure or non-2xx status
///   `stopped`     — poller shut down
///
/// This lets [BindingProcessor] handle HTTP and socket events identically.
class HttpPoller {
  final HttpConfig config;
  final void Function(SocketEvent) onEvent;

  Timer? _timer;
  bool _stopped = false;
  bool _inFlight = false;
  late final HttpClient _client;

  HttpPoller({required this.config, required this.onEvent}) {
    _client = HttpClient()
      ..connectionTimeout = Duration(seconds: config.timeout)
      ..badCertificateCallback =
          config.skipCertVerify ? (_, __, ___) => true : null;
  }

  String get id => config.id;

  Future<void> start() async {
    _stopped = false;
    await _fire(); // fire immediately on start

    if (config.interval > 0) {
      _timer = Timer.periodic(
        Duration(seconds: config.interval),
        (_) { if (!_stopped && !_inFlight) _fire(); },
      );
    }
  }

  Future<void> _fire() async {
    _inFlight = true;
    _emit(SocketEventType.connecting, detail: '${config.method} ${config.url}');

    try {
      final uri     = Uri.parse(config.url);
      final request = await _client
          .openUrl(config.method, uri)
          .timeout(Duration(seconds: config.timeout));

      // Apply headers
      config.headers.forEach(request.headers.set);

      // Write body for non-GET methods
      if (config.body != null && config.method != 'GET') {
        final String bodyStr;
        if (config.body is String) {
          bodyStr = config.body as String;
        } else {
          bodyStr = jsonEncode(config.body);
          request.headers.contentType = ContentType.json;
        }
        final encoded = utf8.encode(bodyStr);
        request.headers.contentLength = encoded.length;
        request.add(encoded);
      }

      final response = await request.close();
      final body     = await response.transform(utf8.decoder).join();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _emit(SocketEventType.message,
            message: body, detail: '${response.statusCode}');
      } else {
        _emit(SocketEventType.error,
            detail: 'HTTP ${response.statusCode}');
      }
    } on TimeoutException {
      _emit(SocketEventType.error, detail: 'timeout after ${config.timeout}s');
    } catch (e) {
      _emit(SocketEventType.error, detail: e.toString());
    } finally {
      _inFlight = false;
    }
  }

  void stop() {
    _stopped = true;
    _timer?.cancel();
    _timer = null;
    _client.close(force: true);
    _emit(SocketEventType.stopped);
  }

  void _emit(SocketEventType type, {String? message, String? detail}) {
    onEvent(SocketEvent(socketId: id, type: type, message: message, detail: detail));
  }
}
