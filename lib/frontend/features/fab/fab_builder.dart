import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import '../../parser/icon_map.dart';

/// Builds the Scaffold `floatingActionButton` from the `"floatingActionButton"` key.
///
/// JSON shape:
/// ```json
/// {
///   "floatingActionButton": {
///     "icon": "add",
///     "label": "New",
///     "tooltip": "Create",
///     "backgroundColor": "#7C83FD",
///     "foregroundColor": "#FFFFFF",
///     "elevation": 6,
///     "variant": "regular",
///     "location": "endFloat"
///   }
/// }
/// ```
///
/// `"variant"` — `regular` (default) · `extended` · `small` · `large`
/// `"location"` — `endFloat` (default) · `centerFloat` · `endDocked` · `centerDocked`
///                `startFloat` · `startTop` · `endTop` · `miniStartTop` · `miniEndTop`
///
/// Omitting `"label"` on `extended` falls back to `regular`.
FloatingActionButton? buildFab(dynamic v) {
  if (v == null) return null;
  final d = v as Map<String, dynamic>;

  final iconData = parseIconData(d['icon']);
  final label    = d['label'] as String?;
  final tooltip  = d['tooltip'] as String?;
  final bg       = parseColor(d['backgroundColor']);
  final fg       = parseColor(d['foregroundColor']);
  final elev     = parseNum(d['elevation']);
  final variant  = d['variant'] as String? ?? (label != null ? 'extended' : 'regular');

  final iconWidget = iconData != null
      ? Icon(iconData, color: fg)
      : const Icon(Icons.add);

  switch (variant) {
    case 'extended':
      if (label == null) break;
      return FloatingActionButton.extended(
        onPressed:       null,
        icon:            iconWidget,
        label:           Text(label, style: fg != null ? TextStyle(color: fg) : null),
        tooltip:         tooltip,
        backgroundColor: bg,
        elevation:       elev,
        heroTag:         null,
      );

    case 'small':
      return FloatingActionButton.small(
        onPressed:       null,
        tooltip:         tooltip,
        backgroundColor: bg,
        foregroundColor: fg,
        elevation:       elev,
        heroTag:         null,
        child:           iconWidget,
      );

    case 'large':
      return FloatingActionButton.large(
        onPressed:       null,
        tooltip:         tooltip,
        backgroundColor: bg,
        foregroundColor: fg,
        elevation:       elev,
        heroTag:         null,
        child:           iconWidget,
      );

    default: break;
  }

  return FloatingActionButton(
    onPressed:       null,
    tooltip:         tooltip,
    backgroundColor: bg,
    foregroundColor: fg,
    elevation:       elev,
    heroTag:         null,
    child:           iconWidget,
  );
}

/// Parses `"location"` into a [FloatingActionButtonLocation].
FloatingActionButtonLocation parseFabLocation(dynamic v) {
  const map = {
    'endFloat':    FloatingActionButtonLocation.endFloat,
    'centerFloat': FloatingActionButtonLocation.centerFloat,
    'endDocked':   FloatingActionButtonLocation.endDocked,
    'centerDocked':FloatingActionButtonLocation.centerDocked,
    'startFloat':  FloatingActionButtonLocation.startFloat,
    'startTop':    FloatingActionButtonLocation.startTop,
    'endTop':      FloatingActionButtonLocation.endTop,
    'miniStartTop':FloatingActionButtonLocation.miniStartTop,
    'miniEndTop':  FloatingActionButtonLocation.miniEndTop,
  };
  return map[v?.toString()] ?? FloatingActionButtonLocation.endFloat;
}
