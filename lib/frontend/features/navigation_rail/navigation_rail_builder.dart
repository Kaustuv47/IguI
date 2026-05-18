import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import '../../parser/icon_map.dart';
import '../body/body_builder.dart';

int navigationRailInitialIndex(dynamic json) {
  if (json == null) return 0;
  final d = json as Map<String, dynamic>;
  return (d['selectedIndex'] as num?)?.toInt() ?? 0;
}

/// Wraps [body] in a Row containing the NavigationRail + optional divider.
Widget buildNavigationRailScaffold({
  required dynamic json,
  required int currentIndex,
  required ValueChanged<int> onTap,
  required Widget body,
}) {
  if (json == null) return body;
  final d = json as Map<String, dynamic>;

  final rail = _buildRail(d, currentIndex, onTap);
  final showDivider = d['showDivider'] as bool? ?? true;

  return Row(
    children: [
      rail,
      if (showDivider) const VerticalDivider(thickness: 1, width: 1),
      Expanded(child: body),
    ],
  );
}

Widget _buildRail(Map<String, dynamic> d, int currentIndex, ValueChanged<int> onTap) {
  final rawDests = (d['destinations'] as List<dynamic>?) ?? [];
  final destinations = rawDests.map((e) {
    final dm           = e as Map<String, dynamic>;
    final iconData     = parseIconData(dm['icon']         as String? ?? '') ?? Icons.circle;
    final selIconData  = parseIconData(dm['selectedIcon'] as String? ?? '');
    final label        = dm['label'] as String? ?? '';
    return NavigationRailDestination(
      icon:         Icon(iconData),
      selectedIcon: selIconData != null ? Icon(selIconData) : null,
      label:        Text(label),
      padding:      parseEdgeInsets(dm['padding']),
      disabled:     dm['disabled'] as bool? ?? false,
    );
  }).toList();

  final labelType = _parseLabelType(d['labelType']);
  final extended  = d['extended'] as bool? ?? false;

  final leading  = d['leading']  != null ? buildWidget(d['leading'])  : null;
  final trailing = d['trailing'] != null ? buildWidget(d['trailing']) : null;

  return NavigationRail(
    destinations:               destinations,
    selectedIndex:              currentIndex.clamp(0, destinations.length - 1),
    onDestinationSelected:      onTap,
    labelType:                  extended ? NavigationRailLabelType.none : labelType,
    extended:                   extended,
    backgroundColor:            parseColor(d['backgroundColor']),
    elevation:                  parseNum(d['elevation']),
    groupAlignment:             parseNum(d['groupAlignment']),
    minWidth:                   parseNum(d['minWidth']),
    minExtendedWidth:           parseNum(d['minExtendedWidth']),
    indicatorColor:             parseColor(d['indicatorColor']),
    indicatorShape:             parseShape(d['indicatorShape']),
    selectedIconTheme:          parseIconTheme(d['selectedIconTheme']),
    unselectedIconTheme:        parseIconTheme(d['unselectedIconTheme']),
    selectedLabelTextStyle:     parseTextStyle(d['selectedLabelStyle']   as Map<String, dynamic>?),
    unselectedLabelTextStyle:   parseTextStyle(d['unselectedLabelStyle'] as Map<String, dynamic>?),
    useIndicator:               d['useIndicator'] as bool?,
    leading:                    leading,
    trailing:                   trailing,
  );
}

NavigationRailLabelType _parseLabelType(dynamic v) {
  const map = {
    'none':     NavigationRailLabelType.none,
    'selected': NavigationRailLabelType.selected,
    'all':      NavigationRailLabelType.all,
  };
  return map[v?.toString()] ?? NavigationRailLabelType.selected;
}
