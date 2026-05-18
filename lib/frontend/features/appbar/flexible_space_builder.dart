import 'package:flutter/material.dart';
import '../../parser/helpers.dart';

/// Builds the AppBar `flexibleSpace` widget from JSON.
///
/// Supported types: "gradient" (default) | "color"
/// gradient supports "gradientType": "linear" (default) | "radial"
///
/// Linear gradient example:
/// ```json
/// "flexibleSpace": {
///   "type": "gradient",
///   "colors": ["#6C63FF", "#9B59B6"],
///   "begin": "topLeft",
///   "end": "bottomRight",
///   "stops": [0.0, 1.0]
/// }
/// ```
///
/// Radial gradient example:
/// ```json
/// "flexibleSpace": {
///   "type": "gradient",
///   "gradientType": "radial",
///   "colors": ["#6C63FF", "#0A0A14"],
///   "center": "topLeft",
///   "radius": 1.5
/// }
/// ```
///
/// Solid color example:
/// ```json
/// "flexibleSpace": { "type": "color", "color": "#1A1A2E" }
/// ```
Widget? buildFlexibleSpace(dynamic v) {
  if (v == null) return null;
  final d = v as Map<String, dynamic>;

  switch (d['type'] as String? ?? 'gradient') {
    case 'color':
      final c = parseColor(d['color']);
      return c != null ? Container(color: c) : null;

    case 'gradient':
    default:
      final colors = (d['colors'] as List<dynamic>?)
          ?.map((c) => parseColor(c) ?? Colors.transparent)
          .toList();
      if (colors == null || colors.isEmpty) return null;

      final stops = (d['stops'] as List?)
          ?.map((s) => (s as num).toDouble())
          .toList();

      final Gradient grad;
      if (d['gradientType'] == 'radial') {
        grad = RadialGradient(
          colors: colors,
          center: parseAlignment(d['center']) ?? Alignment.center,
          radius: parseNum(d['radius']) ?? 0.5,
          stops: stops,
        );
      } else {
        grad = LinearGradient(
          colors: colors,
          begin: parseAlignment(d['begin']) ?? Alignment.topLeft,
          end:   parseAlignment(d['end'])   ?? Alignment.bottomRight,
          stops: stops,
        );
      }

      return Container(decoration: BoxDecoration(gradient: grad));
  }
}
