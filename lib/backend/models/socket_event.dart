enum SocketEventType {
  // Lifecycle
  connecting,
  connected,
  disconnected,
  reconnecting,
  stopped,
  // Server-specific
  clientConnected,
  clientDisconnected,
  // Data
  message,
  // Error
  error,
}

class SocketEvent {
  final String socketId;
  final SocketEventType type;
  final String? message;   // received data (for .message events)
  final String? detail;    // extra info: client address, error text
  final DateTime timestamp;

  SocketEvent({
    required this.socketId,
    required this.type,
    this.message,
    this.detail,
  }) : timestamp = DateTime.now();

  @override
  String toString() =>
      '[${timestamp.toIso8601String()}] $socketId — ${type.name}'
      '${detail != null ? " ($detail)" : ""}'
      '${message != null ? ": $message" : ""}';
}
