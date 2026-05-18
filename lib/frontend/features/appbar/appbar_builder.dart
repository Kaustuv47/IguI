import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import 'leading_builder.dart';
import 'actions_builder.dart';
import 'flexible_space_builder.dart';
import 'tabbar_builder.dart';

export 'tabbar_builder.dart' show buildTabBar;

/// Builds a Flutter [AppBar] from a JSON map.
///
/// Supports all standard AppBar properties. Missing keys fall back to Flutter defaults.
///
/// Top-level JSON key: `"appBar": { ... }`
AppBar buildAppBar(Map<String, dynamic> d) {
  final titleText = d['title'] as String?;

  return AppBar(
    title:                      titleText != null ? Text(titleText) : null,
    leading:                    buildLeading(d['leading']),
    actions:                    buildActions(d['actions']),
    flexibleSpace:              buildFlexibleSpace(d['flexibleSpace']),
    bottom:                     buildTabBar(d['bottom']),
    centerTitle:                d['centerTitle']                as bool?,
    backgroundColor:            parseColor(d['backgroundColor']),
    foregroundColor:            parseColor(d['foregroundColor']),
    shadowColor:                parseColor(d['shadowColor']),
    surfaceTintColor:           parseColor(d['surfaceTintColor']),
    elevation:                  parseNum(d['elevation']),
    scrolledUnderElevation:     parseNum(d['scrolledUnderElevation']),
    toolbarHeight:              parseNum(d['toolbarHeight']),
    titleSpacing:               parseNum(d['titleSpacing']),
    leadingWidth:               parseNum(d['leadingWidth']),
    toolbarOpacity:             parseNum(d['toolbarOpacity'])         ?? 1.0,
    bottomOpacity:              parseNum(d['bottomOpacity'])          ?? 1.0,
    automaticallyImplyLeading:  d['automaticallyImplyLeading']        as bool? ?? true,
    primary:                    d['primary']                          as bool? ?? true,
    forceMaterialTransparency:  d['forceMaterialTransparency']        as bool? ?? false,
    excludeHeaderSemantics:     d['excludeHeaderSemantics']           as bool? ?? false,
    useDefaultSemanticsOrder:   d['useDefaultSemanticsOrder']         as bool? ?? true,
    animateColor:               d['animateColor']                     as bool? ?? false,
    titleTextStyle:             parseTextStyle(d['titleTextStyle']),
    toolbarTextStyle:           parseTextStyle(d['toolbarTextStyle']),
    iconTheme:                  parseIconTheme(d['iconTheme']),
    actionsIconTheme:           parseIconTheme(d['actionsIconTheme']),
    shape:                      parseShape(d['shape']),
    clipBehavior:               parseClip(d['clipBehavior']),
    actionsPadding:             parseEdgeInsets(d['actionsPadding']),
  );
}
