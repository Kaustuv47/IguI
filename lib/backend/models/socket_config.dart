import 'dart:io';

enum SocketType { tcp, udp, websocket }

enum SocketRole {
  // TCP
  client,
  server,
  // UDP
  transmitter,
  receiver,
  multicastTransmitter,
  multicastReceiver,
}

class SocketConfig {
  final String id;
  final SocketType type;
  final SocketRole role;

  // Connection target (TCP client / UDP transmitter / multicast TX)
  final String host;
  final int port;

  // Bind address (TCP server / UDP receiver)
  final String bindAddress;

  // TCP / WebSocket reconnect options
  final bool autoStart;
  final bool reconnect;
  final int reconnectDelaySec;

  // UDP options
  final int ttl;
  final bool broadcast;

  // Multicast options
  final String multicastGroup;
  final String multicastInterface;
  final bool multicastLoopback;

  // WebSocket-specific
  final String wsUrl;              // fully resolved URL (ws:// or wss://)
  final Map<String, dynamic> wsHeaders;
  final bool wsSkipCertVerify;     // accept self-signed certs on wss://

  const SocketConfig({
    required this.id,
    required this.type,
    required this.role,
    this.host               = '127.0.0.1',
    this.port               = 0,
    this.bindAddress        = '0.0.0.0',
    this.autoStart          = true,
    this.reconnect          = true,
    this.reconnectDelaySec  = 3,
    this.ttl                = 1,
    this.broadcast          = false,
    this.multicastGroup     = '',
    this.multicastInterface = '0.0.0.0',
    this.multicastLoopback  = false,
    this.wsUrl              = '',
    this.wsHeaders          = const {},
    this.wsSkipCertVerify   = false,
  });

  factory SocketConfig.fromJson(Map<String, dynamic> j) {
    final typeStr = j['type'] as String? ?? 'tcp';
    final type    = _parseType(typeStr);

    // Resolve WebSocket URL: direct "url" key beats host+port+path+secure
    String wsUrl = '';
    if (type == SocketType.websocket) {
      final raw  = j['url']    as String?;
      final host = j['host']   as String? ?? 'localhost';
      final port = j['port']   as int?    ?? 80;
      final path = j['path']   as String? ?? '/';
      final sec  = j['secure'] as bool?   ?? false;
      wsUrl = raw?.isNotEmpty == true
          ? raw!
          : '${sec ? "wss" : "ws"}://$host:$port${path.startsWith("/") ? path : "/$path"}';
    }

    return SocketConfig(
      id:                  j['id']               as String?  ?? '',
      type:                type,
      role:                _parseRole(j['role']   as String?  ?? 'client'),
      host:                j['host']              as String?  ?? '127.0.0.1',
      port:                j['port']              as int?     ?? 0,
      bindAddress:         j['bindAddress']       as String?  ?? '0.0.0.0',
      autoStart:           j['autoStart']         as bool?    ?? true,
      reconnect:           j['reconnect']         as bool?    ?? true,
      reconnectDelaySec:   j['reconnectDelay']    as int?     ?? 3,
      ttl:                 j['ttl']               as int?     ?? 1,
      broadcast:           j['broadcast']         as bool?    ?? false,
      multicastGroup:      j['multicastGroup']    as String?  ?? '',
      multicastInterface:  j['interface']         as String?  ?? '0.0.0.0',
      multicastLoopback:   j['multicastLoopback'] as bool?    ?? false,
      wsUrl:               wsUrl,
      wsHeaders:           (j['headers'] as Map<String, dynamic>?) ?? const {},
      wsSkipCertVerify:    j['skipCertVerify']    as bool?    ?? false,
    );
  }

  static SocketType _parseType(String s) {
    switch (s) {
      case 'udp':       return SocketType.udp;
      case 'websocket': return SocketType.websocket;
      default:          return SocketType.tcp;
    }
  }

  static SocketRole _parseRole(String s) {
    switch (s) {
      case 'server':               return SocketRole.server;
      case 'transmitter':          return SocketRole.transmitter;
      case 'receiver':             return SocketRole.receiver;
      case 'multicastTransmitter': return SocketRole.multicastTransmitter;
      case 'multicastReceiver':    return SocketRole.multicastReceiver;
      default:                     return SocketRole.client;
    }
  }

  InternetAddress get bindInternetAddress {
    if (bindAddress == '0.0.0.0') return InternetAddress.anyIPv4;
    if (bindAddress == '::')      return InternetAddress.anyIPv6;
    return InternetAddress(bindAddress);
  }
}
