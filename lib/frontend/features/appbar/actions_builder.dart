import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import '../../parser/icon_map.dart';

/// Builds the AppBar `actions` list from JSON.
///
/// Supported item types: "iconButton" (default) | "textButton" | "divider"
/// iconButton supports optional "badge" string overlay.
///
/// Example:
/// ```json
/// "actions": [
///   { "type": "iconButton", "icon": "search", "tooltip": "Search" },
///   { "type": "iconButton", "icon": "notifications", "badge": "3" },
///   { "type": "textButton", "label": "Sign In", "color": "#A78BFA" },
///   { "type": "divider" }
/// ]
/// ```
List<Widget>? buildActions(dynamic v) {
  if (v == null) return null;

  return (v as List<dynamic>).map<Widget>((item) {
    final d = item as Map<String, dynamic>;

    switch (d['type'] as String? ?? 'iconButton') {
      case 'textButton':
        return TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(foregroundColor: parseColor(d['color'])),
          child: Text(
            d['label']?.toString() ?? '',
            style: parseTextStyle(d['textStyle']),
          ),
        );

      case 'divider':
        return const VerticalDivider(indent: 12, endIndent: 12, thickness: 1);

      case 'iconButton':
      default:
        final ic = parseIconData(d['icon']);
        if (ic == null) return const SizedBox.shrink();

        Widget iconWidget = Icon(
          ic,
          size: parseNum(d['size']),
          color: parseColor(d['color']),
        );

        final badge = d['badge'] as String?;
        if (badge != null) {
          iconWidget = Badge(
            label: Text(badge, style: const TextStyle(fontSize: 10)),
            child: iconWidget,
          );
        }

        return IconButton(
          icon: iconWidget,
          tooltip: d['tooltip'] as String?,
          onPressed: () {},
        );
    }
  }).toList();
}
