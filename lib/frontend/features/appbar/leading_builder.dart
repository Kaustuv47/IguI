import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import '../../parser/icon_map.dart';

/// Builds the AppBar `leading` widget from JSON.
///
/// Supported types: "iconButton" (default) | "backButton" | "closeButton" | "text"
///
/// Example:
/// ```json
/// "leading": { "type": "iconButton", "icon": "menu", "color": "#FFFFFF", "tooltip": "Menu" }
/// ```
Widget? buildLeading(dynamic v) {
  if (v == null) return null;
  final d = v as Map<String, dynamic>;

  switch (d['type'] as String? ?? 'iconButton') {
    case 'backButton':
      return BackButton(color: parseColor(d['color']));

    case 'closeButton':
      return CloseButton(color: parseColor(d['color']));

    case 'text':
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            d['text']?.toString() ?? '',
            style: parseTextStyle(d['textStyle']),
          ),
        ),
      );

    case 'iconButton':
    default:
      final ic = parseIconData(d['icon']);
      if (ic == null) return null;
      return IconButton(
        icon: Icon(ic, size: parseNum(d['size']), color: parseColor(d['color'])),
        tooltip: d['tooltip'] as String?,
        onPressed: () {},
      );
  }
}
