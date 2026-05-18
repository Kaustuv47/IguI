import 'package:flutter/material.dart';
import '../../parser/helpers.dart';
import '../../parser/icon_map.dart';
import '../body/body_builder.dart';

/// Builds the Scaffold `drawer` from the top-level `"drawer"` JSON key.
///
/// ```json
/// "drawer": {
///   "backgroundColor": "#1A1A2E",
///   "width": 280,
///   "header": {
///     "type": "userAccount",
///     "backgroundColor": "#7C83FD",
///     "accountName": "Jane Smith",
///     "accountEmail": "jane@example.com"
///   },
///   "items": [
///     { "type": "tile", "icon": "home",     "title": "Home",     "selected": true },
///     { "type": "divider" },
///     { "type": "tile", "icon": "settings", "title": "Settings" }
///   ]
/// }
/// ```
Drawer? buildDrawer(dynamic v) {
  if (v == null) return null;
  final d = v as Map<String, dynamic>;

  final bg    = parseColor(d['backgroundColor']);
  final width = parseNum(d['width']);

  final children = <Widget>[
    if (d['header'] != null) _buildHeader(d['header']),
    ...(_buildItems(d['items'])),
  ];

  return Drawer(
    backgroundColor: bg,
    width:           width,
    child: ListView(
      padding:  EdgeInsets.zero,
      children: children,
    ),
  );
}

// ── Header ───────────────────────────────────────────────────────────────────

Widget _buildHeader(dynamic v) {
  if (v == null) return const SizedBox.shrink();
  final d = v as Map<String, dynamic>;

  switch (d['type'] as String? ?? 'basic') {
    case 'userAccount':
      return UserAccountsDrawerHeader(
        decoration: BoxDecoration(
          color: parseColor(d['backgroundColor']),
          image: d['backgroundImage'] != null
              ? DecorationImage(
                  image: NetworkImage(d['backgroundImage'] as String),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        accountName: Text(
          d['accountName'] as String? ?? '',
          style: parseTextStyle(d['nameStyle']),
        ),
        accountEmail: Text(
          d['accountEmail'] as String? ?? '',
          style: parseTextStyle(d['emailStyle']),
        ),
        currentAccountPicture: d['avatar'] != null
            ? CircleAvatar(
                backgroundColor: parseColor(d['avatar']['backgroundColor']),
                backgroundImage: d['avatar']['src'] != null
                    ? NetworkImage(d['avatar']['src'] as String)
                    : null,
                child: d['avatar']['initials'] != null
                    ? Text(
                        d['avatar']['initials'] as String,
                        style: parseTextStyle(d['avatar']['initialsStyle']),
                      )
                    : null,
              )
            : null,
        margin: parseEdgeInsets(d['margin']),
      );

    case 'basic':
      return DrawerHeader(
        decoration: BoxDecoration(color: parseColor(d['backgroundColor'])),
        padding:    parseEdgeInsets(d['padding']) ?? const EdgeInsets.all(16),
        margin:     parseEdgeInsets(d['margin']),
        child: d['child'] != null ? buildWidget(d['child']) : null,
      );

    case 'custom':
      return d['child'] != null ? buildWidget(d['child']) : const SizedBox.shrink();

    default:
      return const SizedBox.shrink();
  }
}

// ── Items ────────────────────────────────────────────────────────────────────

List<Widget> _buildItems(dynamic v) {
  if (v == null) return [];
  return (v as List<dynamic>).map(_buildItem).toList();
}

Widget _buildItem(dynamic v) {
  final d = v as Map<String, dynamic>;
  switch (d['type'] as String? ?? 'tile') {
    case 'divider':
      return Divider(
        color:     parseColor(d['color']),
        thickness: parseNum(d['thickness']),
        indent:    parseNum(d['indent']),
        endIndent: parseNum(d['endIndent']),
      );

    case 'widget':
      return buildWidget(d['child']);

    default: // tile
      final iconData    = parseIconData(d['icon']);
      final trailingIcon = parseIconData(d['trailingIcon']);
      return ListTile(
        leading:      iconData != null
            ? Icon(iconData, color: parseColor(d['iconColor']))
            : null,
        title:        d['title'] != null
            ? Text(d['title'] as String, style: parseTextStyle(d['titleStyle']))
            : null,
        subtitle:     d['subtitle'] != null
            ? Text(d['subtitle'] as String, style: parseTextStyle(d['subtitleStyle']))
            : null,
        trailing:     trailingIcon != null
            ? Icon(trailingIcon, color: parseColor(d['trailingIconColor']))
            : null,
        selected:     d['selected'] as bool? ?? false,
        selectedColor:        parseColor(d['selectedColor']),
        selectedTileColor:    parseColor(d['selectedTileColor']),
        tileColor:            parseColor(d['tileColor']),
        contentPadding:       parseEdgeInsets(d['padding']),
        dense:                d['dense'] as bool?,
        enabled:              d['enabled'] as bool? ?? true,
        onTap:                null,
      );
  }
}
