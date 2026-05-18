final _pattern = RegExp(r'\{\{(\w+)\}\}');

/// Recursively walks [node] and replaces every `{{varName}}` in string
/// values with the corresponding entry from [state].
///
/// - Strings  → `{{var}}` substituted; unknown vars → empty string
/// - Maps     → values resolved recursively (keys are never substituted)
/// - Lists    → elements resolved recursively
/// - Other    → returned unchanged (bool, int, double pass through as-is)
dynamic resolveTemplates(dynamic node, Map<String, dynamic> state) {
  if (node is String) {
    return node.replaceAllMapped(
      _pattern,
      (m) => state[m.group(1)]?.toString() ?? '',
    );
  }
  if (node is Map<String, dynamic>) {
    return node.map((k, v) => MapEntry(k, resolveTemplates(v, state)));
  }
  if (node is List) {
    return node.map((e) => resolveTemplates(e, state)).toList();
  }
  return node;
}
