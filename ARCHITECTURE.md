# igui Reactive State Architecture

## Overview

igui uses a **one-way reactive data binding** system to connect backend sockets to frontend widgets entirely through JSON — no Dart code required.

```
Socket event
     │
     ▼
BindingProcessor          reads "bind" config from each socket
     │  writes
     ▼
 StateStore               Map<String, dynamic> + broadcast stream
     │  triggers
     ▼
RenderedScreen            StreamBuilder rebuilds on every state change
     │  resolves
     ▼
Template Resolver         replaces {{varName}} in body JSON tree
     │  passes resolved JSON
     ▼
 Body Builders            pure functions — no state knowledge needed
```

This is deliberately **one-directional**. Widgets never write to state. Sockets never read from state. The StateStore is the single source of truth for a rendered screen.

---

## JSON Structure

A full reactive app uses four top-level keys:

```json
{
  "state":   { ... },     ← named variables with initial values
  "sockets": [ ... ],     ← each socket declares its "bind" rules
  "body":    { ... },     ← widgets use {{varName}} in any string value
  "app":     { ... }      ← theme (unchanged)
}
```

---

## 1. State Declaration (`"state"` key)

Declares all variables the screen can hold, with their initial (default) values. The type of the initial value determines how it is treated:

```json
"state": {
  "cpu_load":    "0%",
  "mem_used":    "0 MB",
  "connected":   false,
  "status":      "disconnected",
  "status_color":"#888888",
  "msg_count":   0,
  "last_msg":    ""
}
```

| Initial value type | Treated as |
|---|---|
| `"string"` | string — safe for `{{var}}` in any text |
| `true` / `false` | bool — safe for color/style bindings via `{{var}}` |
| `0` / `3.14` | number — rendered as its string form in templates |

All variables must be declared here. Referencing an undeclared variable in a template renders as an empty string.

---

## 2. Socket Bindings (`"bind"` key on each socket)

Each socket entry in `"sockets"` can have an optional `"bind"` object that maps socket events to state writes.

### Supported event keys

| JSON key | Fires when |
|---|---|
| `"onMessage"` | data arrives (receivers, TCP client/server) |
| `"onConnect"` | socket becomes ready |
| `"onDisconnect"` | TCP client loses connection |
| `"onReconnecting"` | TCP client waiting before retry |
| `"onError"` | any socket error |
| `"onClientConnect"` | TCP server: a new client joined |
| `"onClientDisconnect"` | TCP server: a client left |

### Form A — raw string write

Writes the raw incoming message string to a single state variable:

```json
"bind": {
  "onMessage": "last_msg"
}
```

### Form B — fixed value write

Writes one or more fixed values when an event fires. Used for lifecycle events:

```json
"bind": {
  "onConnect":    { "connected": true,  "status": "online",  "status_color": "#4ADE80" },
  "onDisconnect": { "connected": false, "status": "offline", "status_color": "#888888" },
  "onReconnecting":{ "status": "reconnecting…", "status_color": "#FB923C" },
  "onError":      { "status": "error",           "status_color": "#FF4444" }
}
```

### Form C — JSON message parsing

When the socket sends structured JSON, extract individual fields into state variables:

```json
"bind": {
  "onMessage": {
    "parse": "json",
    "map": {
      "cpu_load": "cpu",
      "mem_used": "memory",
      "status":   "state"
    }
  }
}
```

`"map"` entries are `"state_variable": "json_field"` — top-level fields only.
If parsing fails (message is not valid JSON), the raw string is ignored and state is not updated.

### Form D — template write (prefix/suffix)

Writes a formatted string built from the incoming message:

```json
"bind": {
  "onMessage": {
    "write": "cpu_display",
    "prefix": "CPU: ",
    "suffix": "%"
  }
}
```

### Combining forms

All four event keys can coexist on one socket, and each can use a different form:

```json
{
  "id": "sensor",
  "type": "tcp",
  "role": "client",
  "host": "192.168.1.10",
  "port": 9000,
  "bind": {
    "onMessage": {
      "parse": "json",
      "map": {
        "cpu_load": "cpu",
        "mem_used": "mem"
      }
    },
    "onConnect":    { "status": "online",  "dot_color": "#4ADE80" },
    "onDisconnect": { "status": "offline", "dot_color": "#888888" },
    "onError":      { "status": "error",   "dot_color": "#FF4444" }
  }
}
```

---

## 3. Template Syntax in Widgets

Any **string value** anywhere in the `"body"` JSON tree can embed state variables using `{{varName}}`:

```json
{ "type": "text",  "value": "Status: {{status}}" }
{ "type": "text",  "value": "CPU {{cpu_load}} · MEM {{mem_used}}" }
{ "type": "container", "decoration": { "color": "{{dot_color}}" } }
{ "type": "text",  "style": { "color": "{{status_color}}" } }
```

Rules:
- `{{varName}}` is replaced with `state[varName].toString()` before the widget is built
- Multiple variables per string are allowed
- An unknown variable name renders as an empty string
- Non-string JSON values (booleans, numbers, nested objects) are **not** template-resolved — they are passed through as-is

---

## 4. StateStore (internal)

`lib/backend/state/state_store.dart`

```dart
class StateStore {
  final Map<String, dynamic> _state;
  final _ctrl = StreamController<Map<String, dynamic>>.broadcast();

  StateStore(Map<String, dynamic> initial) : _state = Map.of(initial);

  Stream<Map<String, dynamic>> get stream => _ctrl.stream;
  Map<String, dynamic> get snapshot => Map.unmodifiable(_state);

  void set(String key, dynamic value) {
    _state[key] = value;
    _ctrl.add(Map.unmodifiable(_state));
  }

  // Atomic batch write — one stream event for all changes
  void setAll(Map<String, dynamic> updates) {
    _state.addAll(updates);
    _ctrl.add(Map.unmodifiable(_state));
  }

  void dispose() => _ctrl.close();
}
```

Key properties:
- **Per-screen** — created from `"state"` when `RenderedScreen` initialises, disposed with it
- **Broadcast stream** — multiple `StreamBuilder` widgets could subscribe simultaneously
- **Atomic batch writes** — `setAll()` emits one stream event even for multi-variable updates, preventing intermediate renders

---

## 5. Template Resolver (internal)

`lib/frontend/parser/template_resolver.dart`

```dart
dynamic resolveTemplates(dynamic node, Map<String, dynamic> state) {
  if (node is String) {
    return node.replaceAllMapped(
      RegExp(r'\{\{(\w+)\}\}'),
      (m) => state[m.group(1)]?.toString() ?? '',
    );
  }
  if (node is Map<String, dynamic>) {
    return node.map((k, v) => MapEntry(k, resolveTemplates(v, state)));
  }
  if (node is List) {
    return node.map((e) => resolveTemplates(e, state)).toList();
  }
  return node; // bool, int, double — pass through unchanged
}
```

Called inside `StreamBuilder.builder` before `buildBody()`. The body JSON tree is walked once per state change; widget builders receive fully-resolved JSON with no knowledge of templates or state.

---

## 6. Renderer Integration

`RenderedScreen` initialises `StateStore` from `"state"`, passes it to `BindingProcessor`, and wraps the body in a `StreamBuilder`:

```dart
// Pseudocode — see rendered_screen.dart for full implementation
body: StreamBuilder<Map<String, dynamic>>(
  initialData: _store.snapshot,
  stream:      _store.stream,
  builder: (context, snap) {
    final resolved = resolveTemplates(widget.data['body'], snap.data!);
    return buildBody(resolved);
  },
),
```

---

## 7. BindingProcessor (internal)

`lib/backend/state/binding_processor.dart`

Subscribes to `SocketService.events` and applies bind rules to `StateStore`:

```dart
class BindingProcessor {
  BindingProcessor({required SocketService sockets, required StateStore store}) {
    sockets.events.listen((event) => _handle(event, store));
  }

  void _handle(SocketEvent event, StateStore store) {
    final bind = /* bind config for event.socketId */;
    if (bind == null) return;

    switch (event.type) {
      case SocketEventType.message:      _apply(bind['onMessage'], event.message, store);
      case SocketEventType.connected:    _applyFixed(bind['onConnect'], store);
      case SocketEventType.disconnected: _applyFixed(bind['onDisconnect'], store);
      case SocketEventType.reconnecting: _applyFixed(bind['onReconnecting'], store);
      case SocketEventType.error:        _applyFixed(bind['onError'], store);
      case SocketEventType.clientConnected:    _applyFixed(bind['onClientConnect'], store);
      case SocketEventType.clientDisconnected: _applyFixed(bind['onClientDisconnect'], store);
      default: break;
    }
  }
}
```

---

## Complete Example

```json
{
  "app": { "backgroundColor": "#0D0D1A", "seedColor": "#7C83FD", "brightness": "dark" },

  "state": {
    "cpu_load":    "—",
    "mem_used":    "—",
    "status":      "connecting…",
    "dot_color":   "#FB923C",
    "last_msg":    ""
  },

  "sockets": [
    {
      "id":   "sensor",
      "type": "tcp",
      "role": "client",
      "host": "192.168.1.10",
      "port": 9000,
      "bind": {
        "onMessage": {
          "parse": "json",
          "map": {
            "cpu_load": "cpu",
            "mem_used": "mem"
          }
        },
        "onConnect":     { "status": "online",         "dot_color": "#4ADE80" },
        "onDisconnect":  { "status": "offline",        "dot_color": "#888888" },
        "onReconnecting":{ "status": "reconnecting…",  "dot_color": "#FB923C" },
        "onError":       { "status": "error",          "dot_color": "#FF4444" }
      }
    }
  ],

  "appBar": {
    "title": "Sensor Monitor",
    "backgroundColor": "#1A1A2E",
    "foregroundColor": "#E0E0FF",
    "surfaceTintColor": "#00000000"
  },

  "body": {
    "type": "column",
    "mainAxisAlignment": "center",
    "crossAxisAlignment": "center",
    "children": [
      {
        "type": "container",
        "decoration": { "color": "{{dot_color}}", "shape": "circle" },
        "width": 12,
        "height": 12
      },
      { "type": "sizedBox", "height": 8 },
      {
        "type": "text",
        "value": "{{status}}",
        "style": { "fontSize": 14, "color": "#AAAACC" }
      },
      { "type": "sizedBox", "height": 32 },
      {
        "type": "text",
        "value": "CPU  {{cpu_load}}",
        "style": { "fontSize": 36, "fontWeight": "w700", "color": "#FFFFFF" }
      },
      { "type": "sizedBox", "height": 8 },
      {
        "type": "text",
        "value": "MEM  {{mem_used}}",
        "style": { "fontSize": 36, "fontWeight": "w700", "color": "#7C83FD" }
      }
    ]
  }
}
```

When the TCP client connects, `dot_color` turns green and `status` shows `"online"`. Each incoming JSON message like `{"cpu": "38%", "mem": "5.2 GB"}` immediately updates the displayed values. No Dart code. No rebuilds except when state actually changes.

---

## Design Rationale

| Decision | Reason |
|---|---|
| One-way flow only | Easier to reason about; no circular update loops |
| `{{}}` mustache syntax | Familiar (Handlebars, Vue, Jinja), unambiguous in JSON strings, no extra keys |
| Template resolved before builders | Builders stay pure functions; no state plumbing through the widget tree |
| `setAll()` atomic batch | Prevents intermediate renders when multiple vars update from one event |
| Per-screen StateStore | No global state leaking between loaded JSON apps; clean lifecycle |
| Broadcast stream | Future-proof: multiple independent `StreamBuilder` widgets could subscribe |
| Top-level `"state"` declaration | Explicit defaults visible at a glance; unknown variables fail silently (empty string) |

---

## Files

| File | Role |
|---|---|
| `lib/backend/state/state_store.dart` | StateStore class |
| `lib/backend/state/binding_processor.dart` | Maps socket events → StateStore writes |
| `lib/frontend/parser/template_resolver.dart` | `{{var}}` substitution in JSON tree |
| `lib/backend/models/socket_config.dart` | Add `bind` field to SocketConfig |
| `lib/frontend/renderer/rendered_screen.dart` | Init StateStore, wire StreamBuilder |
