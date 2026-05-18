import 'dart:async';

/// Single source of truth for a rendered screen's named variables.
///
/// Initialised from the top-level `"state"` JSON key:
/// ```json
/// "state": { "status": "offline", "cpu": "0%", "dot_color": "#888888" }
/// ```
///
/// Widgets read via `{{varName}}` template syntax (resolved before build).
/// Sockets write via [set] / [setAll] through [BindingProcessor].
class StateStore {
  final Map<String, dynamic> _state;
  final _ctrl = StreamController<Map<String, dynamic>>.broadcast();

  StateStore(Map<String, dynamic> initial) : _state = Map.of(initial);

  /// Current state snapshot — unmodifiable copy.
  Map<String, dynamic> get snapshot => Map.unmodifiable(_state);

  /// Stream of state snapshots — emits after every write.
  Stream<Map<String, dynamic>> get stream => _ctrl.stream;

  /// Write a single variable and emit.
  void set(String key, dynamic value) {
    _state[key] = value;
    _ctrl.add(Map.unmodifiable(_state));
  }

  /// Write multiple variables atomically — emits once for all changes.
  void setAll(Map<String, dynamic> updates) {
    if (updates.isEmpty) return;
    _state.addAll(updates);
    _ctrl.add(Map.unmodifiable(_state));
  }

  void dispose() => _ctrl.close();
}
