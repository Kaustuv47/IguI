import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import 'leading_builder.dart';
import 'actions_builder.dart';
import 'flexible_space_builder.dart';
import 'tabbar_builder.dart';

/// Builds a [SliverAppBar] from the `"sliverAppBar"` JSON key.
///
/// ```json
/// "sliverAppBar": {
///   "title":           "My App",
///   "pinned":          true,
///   "floating":        false,
///   "snap":            false,
///   "expandedHeight":  220,
///   "collapsedHeight": 56,
///   "backgroundColor": "#1A1A2E",
///   "foregroundColor": "#E0E0FF",
///   "elevation":       0,
///   "stretch":         true,
///   "forceElevated":   false,
///   "leading":         { "type": "iconButton", "icon": "menu" },
///   "actions":         [ { "type": "iconButton", "icon": "search" } ],
///   "flexibleSpace": {
///     "title":        "Collapsed Title",
///     "centerTitle":  true,
///     "collapseMode": "parallax",
///     "stretchModes": ["zoomBackground"],
///     "background": {
///       "type": "gradient",
///       "colors": ["#7C83FD", "#0D0D1A"],
///       "begin": "topCenter",
///       "end":   "bottomCenter"
///     }
///   }
/// }
/// ```
///
/// `"collapseMode"` — `parallax` (default) · `pin` · `none`
/// `"stretchModes"` — array: `zoomBackground` · `blurBackground` · `fadeTitle`
SliverAppBar buildSliverAppBar(Map<String, dynamic> d) {
  final titleText = d['title'] as String?;
  final flexData  = d['flexibleSpace'] as Map<String, dynamic>?;

  return SliverAppBar(
    title:                     titleText != null ? Text(titleText) : null,
    leading:                   buildLeading(d['leading']),
    actions:                   buildActions(d['actions']),
    bottom:                    buildTabBar(d['bottom']),
    centerTitle:               d['centerTitle']               as bool?,
    pinned:                    d['pinned']                    as bool? ?? false,
    floating:                  d['floating']                  as bool? ?? false,
    snap:                      d['snap']                      as bool? ?? false,
    stretch:                   d['stretch']                   as bool? ?? false,
    forceElevated:             d['forceElevated']             as bool? ?? false,
    primary:                   d['primary']                   as bool? ?? true,
    automaticallyImplyLeading: d['automaticallyImplyLeading'] as bool? ?? true,
    expandedHeight:            parseNum(d['expandedHeight']),
    collapsedHeight:           parseNum(d['collapsedHeight']),
    toolbarHeight:             parseNum(d['toolbarHeight'])   ?? kToolbarHeight,
    titleSpacing:              parseNum(d['titleSpacing']),
    leadingWidth:              parseNum(d['leadingWidth']),
    elevation:                 parseNum(d['elevation']),
    scrolledUnderElevation:    parseNum(d['scrolledUnderElevation']),
    stretchTriggerOffset:      parseNum(d['stretchTriggerOffset']) ?? 100.0,
    backgroundColor:           parseColor(d['backgroundColor']),
    foregroundColor:           parseColor(d['foregroundColor']),
    shadowColor:               parseColor(d['shadowColor']),
    surfaceTintColor:          parseColor(d['surfaceTintColor']),
    titleTextStyle:            parseTextStyle(d['titleTextStyle']),
    toolbarTextStyle:          parseTextStyle(d['toolbarTextStyle']),
    iconTheme:                 parseIconTheme(d['iconTheme']),
    actionsIconTheme:          parseIconTheme(d['actionsIconTheme']),
    shape:                     parseShape(d['shape']),
    flexibleSpace:             flexData != null ? _buildFlexibleSpaceBar(flexData) : null,
  );
}

FlexibleSpaceBar _buildFlexibleSpaceBar(Map<String, dynamic> d) {
  final titleText = d['title'] as String?;
  final bgData    = d['background'] as Map<String, dynamic>?;

  return FlexibleSpaceBar(
    title:        titleText != null
        ? Text(titleText, style: parseTextStyle(d['titleStyle']))
        : null,
    centerTitle:  d['centerTitle'] as bool? ?? true,
    collapseMode: _parseCollapseMode(d['collapseMode']),
    stretchModes: _parseStretchModes(d['stretchModes']),
    background:   bgData != null ? buildFlexibleSpace(bgData) : null,
  );
}

CollapseMode _parseCollapseMode(dynamic v) {
  const map = {
    'pin':      CollapseMode.pin,
    'none':     CollapseMode.none,
    'parallax': CollapseMode.parallax,
  };
  return map[v?.toString()] ?? CollapseMode.parallax;
}

List<StretchMode> _parseStretchModes(dynamic v) {
  if (v == null) return const [StretchMode.zoomBackground];
  const map = {
    'zoomBackground':  StretchMode.zoomBackground,
    'blurBackground':  StretchMode.blurBackground,
    'fadeTitle':       StretchMode.fadeTitle,
  };
  return (v as List<dynamic>)
      .map((s) => map[s.toString()] ?? StretchMode.zoomBackground)
      .toList();
}
