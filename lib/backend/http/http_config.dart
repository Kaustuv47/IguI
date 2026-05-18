/// Configuration for a single HTTP endpoint declared in the `"http"` JSON array.
///
/// ```json
/// {
///   "id":       "weather",
///   "method":   "GET",
///   "url":      "https://api.example.com/data",
///   "headers":  { "Authorization": "Bearer token" },
///   "body":     { "key": "value" },
///   "autoStart": true,
///   "interval":  30,
///   "timeout":   10,
///   "skipCertVerify": false
/// }
/// ```
///
/// `"interval"` — polling period in seconds. Omit or set to `0` for one-shot.
/// `"body"` — string sent as-is, or object JSON-encoded with Content-Type: application/json.
class HttpConfig {
  final String id;
  final String method;           // GET · POST · PUT · PATCH · DELETE
  final String url;
  final Map<String, String> headers;
  final dynamic body;            // String or Map — used for POST/PUT/PATCH
  final bool autoStart;
  final int interval;            // seconds; 0 = one-shot
  final int timeout;             // seconds
  final bool skipCertVerify;

  const HttpConfig({
    required this.id,
    required this.method,
    required this.url,
    this.headers       = const {},
    this.body,
    this.autoStart     = true,
    this.interval      = 0,
    this.timeout       = 10,
    this.skipCertVerify = false,
  });

  factory HttpConfig.fromJson(Map<String, dynamic> j) {
    // headers values must be strings
    final rawHeaders = j['headers'] as Map<String, dynamic>? ?? {};
    final headers    = rawHeaders.map((k, v) => MapEntry(k, v.toString()));

    return HttpConfig(
      id:             j['id']             as String?  ?? '',
      method:         (j['method']        as String?  ?? 'GET').toUpperCase(),
      url:            j['url']            as String?  ?? '',
      headers:        headers,
      body:           j['body'],
      autoStart:      j['autoStart']      as bool?    ?? true,
      interval:       j['interval']       as int?     ?? 0,
      timeout:        j['timeout']        as int?     ?? 10,
      skipCertVerify: j['skipCertVerify'] as bool?    ?? false,
    );
  }
}
