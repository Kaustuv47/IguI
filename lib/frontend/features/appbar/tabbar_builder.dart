import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import '../../parser/icon_map.dart';

/// Builds a TabBar `bottom` widget from JSON.
///
/// Each tab supports: "label", "icon", "iconSize"
/// - icon only  → icon tab
/// - label only → text tab
/// - both       → stacked icon + label
///
/// Example:
/// ```json
/// "bottom": {
///   "type": "tabBar",
///   "indicatorColor": "#A78BFA",
///   "indicatorWeight": 3,
///   "indicatorSize": "label",
///   "labelColor": "#A78BFA",
///   "unselectedLabelColor": "#555577",
///   "isScrollable": false,
///   "dividerColor": "#1E1E3A",
///   "labelStyle": { "fontSize": 13, "fontWeight": "w600" },
///   "tabs": [
///     { "label": "Home",    "icon": "home" },
///     { "label": "Explore", "icon": "explore" }
///   ]
/// }
/// ```
PreferredSizeWidget? buildTabBar(dynamic v) {
  if (v == null) return null;
  final d = v as Map<String, dynamic>;
  if (d['type'] != 'tabBar') return null;

  final tabs = (d['tabs'] as List<dynamic>? ?? []).map<Tab>((t) {
    final td     = t as Map<String, dynamic>;
    final label  = td['label'] as String?;
    final ic     = parseIconData(td['icon']);
    final icSize = parseNum(td['iconSize']) ?? 20.0;

    if (ic != null && label != null) {
      return Tab(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ic, size: icSize),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11)),
          ],
        ),
      );
    }
    return Tab(
      text: label,
      icon: ic != null ? Icon(ic, size: icSize) : null,
    );
  }).toList();

  return TabBar(
    tabs:                 tabs,
    indicatorColor:       parseColor(d['indicatorColor']),
    indicatorWeight:      parseNum(d['indicatorWeight']) ?? 2.0,
    indicatorSize:        d['indicatorSize'] == 'label'
                            ? TabBarIndicatorSize.label
                            : TabBarIndicatorSize.tab,
    labelColor:           parseColor(d['labelColor']),
    unselectedLabelColor: parseColor(d['unselectedLabelColor']),
    labelStyle:           parseTextStyle(d['labelStyle']),
    unselectedLabelStyle: parseTextStyle(d['unselectedLabelStyle']),
    isScrollable:         d['isScrollable'] as bool? ?? false,
    dividerColor:         parseColor(d['dividerColor']),
    tabAlignment:         parseTabAlignment(d['tabAlignment']),
    overlayColor:         d['overlayColor'] != null
                            ? WidgetStateProperty.all(parseColor(d['overlayColor']))
                            : null,
  );
}
