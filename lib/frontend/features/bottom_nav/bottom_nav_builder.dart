import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import '../../parser/icon_map.dart';

/// Builds a [BottomNavigationBar] from the `"bottomNavigationBar"` JSON key.
///
/// ```json
/// "bottomNavigationBar": {
///   "currentIndex": 0,
///   "backgroundColor": "#1A1A2E",
///   "selectedItemColor": "#7C83FD",
///   "unselectedItemColor": "#5555AA",
///   "type": "fixed",
///   "elevation": 8,
///   "showSelectedLabels": true,
///   "showUnselectedLabels": true,
///   "selectedFontSize": 12,
///   "unselectedFontSize": 10,
///   "items": [
///     { "icon": "home",   "label": "Home",    "activeIcon": "home" },
///     { "icon": "search", "label": "Search" },
///     { "icon": "person", "label": "Profile" }
///   ]
/// }
/// ```
///
/// `"type"` — `fixed` (default) · `shifting`
BottomNavigationBar? buildBottomNav({
  required dynamic json,
  required int currentIndex,
  required ValueChanged<int> onTap,
}) {
  if (json == null) return null;
  final d = json as Map<String, dynamic>;

  final items = _parseItems(d['items']);
  if (items.isEmpty) return null;

  return BottomNavigationBar(
    currentIndex:          currentIndex.clamp(0, items.length - 1),
    onTap:                 onTap,
    items:                 items,
    backgroundColor:       parseColor(d['backgroundColor']),
    selectedItemColor:     parseColor(d['selectedItemColor']),
    unselectedItemColor:   parseColor(d['unselectedItemColor']),
    type:                  _parseType(d['type']),
    elevation:             parseNum(d['elevation']),
    showSelectedLabels:    d['showSelectedLabels'] as bool? ?? true,
    showUnselectedLabels:  d['showUnselectedLabels'] as bool? ?? true,
    selectedFontSize:      parseNum(d['selectedFontSize']) ?? 14,
    unselectedFontSize:    parseNum(d['unselectedFontSize']) ?? 12,
    selectedLabelStyle:    parseTextStyle(d['selectedLabelStyle']),
    unselectedLabelStyle:  parseTextStyle(d['unselectedLabelStyle']),
    iconSize:              parseNum(d['iconSize']) ?? 24,
  );
}

List<BottomNavigationBarItem> _parseItems(dynamic v) {
  if (v == null) return [];
  return (v as List<dynamic>).map((item) {
    final d          = item as Map<String, dynamic>;
    final iconData   = parseIconData(d['icon'])   ?? Icons.circle;
    final activeData = parseIconData(d['activeIcon']);
    return BottomNavigationBarItem(
      icon:        Icon(iconData),
      activeIcon:  activeData != null ? Icon(activeData) : Icon(iconData),
      label:       d['label'] as String? ?? '',
      tooltip:     d['tooltip'] as String?,
      backgroundColor: parseColor(d['backgroundColor']),
    );
  }).toList();
}

BottomNavigationBarType _parseType(dynamic v) =>
    v?.toString() == 'shifting'
        ? BottomNavigationBarType.shifting
        : BottomNavigationBarType.fixed;

/// Returns the initial index declared in JSON (or 0).
int bottomNavInitialIndex(dynamic json) {
  if (json == null) return 0;
  return ((json as Map<String, dynamic>)['currentIndex'] as num?)?.toInt() ?? 0;
}
