import 'package:flutter/material.dart';

Color? parseColor(dynamic v) {
  if (v == null) return null;
  final hex = v.toString().replaceAll('#', '').replaceAll('0x', '');
  if (hex.length == 6) return Color(int.parse('FF$hex', radix: 16));
  if (hex.length == 8) return Color(int.parse(hex, radix: 16));
  return null;
}

TextStyle? parseTextStyle(dynamic v) {
  if (v == null) return null;
  final d = v as Map<String, dynamic>;
  return TextStyle(
    color:         parseColor(d['color']),
    fontSize:      parseNum(d['fontSize']),
    fontWeight:    parseFontWeight(d['fontWeight']),
    fontStyle:     d['italic'] == true ? FontStyle.italic : null,
    letterSpacing: parseNum(d['letterSpacing']),
    wordSpacing:   parseNum(d['wordSpacing']),
    height:        parseNum(d['height']),
    fontFamily:    d['fontFamily'] as String?,
    decoration:    parseTextDecoration(d['decoration']),
  );
}

IconThemeData? parseIconTheme(dynamic v) {
  if (v == null) return null;
  final d = v as Map<String, dynamic>;
  return IconThemeData(
    color:   parseColor(d['color']),
    size:    parseNum(d['size']),
    opacity: parseNum(d['opacity']),
  );
}

ShapeBorder? parseShape(dynamic v) {
  if (v == null) return null;
  final d = v as Map<String, dynamic>;
  switch (d['type'] as String? ?? 'roundedRectangle') {
    case 'stadium': return const StadiumBorder();
    case 'circle':  return const CircleBorder();
    default:
      return RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(parseNum(d['radius']) ?? 0.0),
        side: d['borderColor'] != null
            ? BorderSide(
                color: parseColor(d['borderColor'])!,
                width: parseNum(d['borderWidth']) ?? 1.0,
              )
            : BorderSide.none,
      );
  }
}

EdgeInsetsGeometry? parseEdgeInsets(dynamic v) {
  if (v == null) return null;
  if (v is num) return EdgeInsets.all(v.toDouble());
  final d = v as Map<String, dynamic>;
  if (d['all'] != null) return EdgeInsets.all(parseNum(d['all'])!);
  if (d['horizontal'] != null || d['vertical'] != null) {
    return EdgeInsets.symmetric(
      horizontal: parseNum(d['horizontal']) ?? 0,
      vertical:   parseNum(d['vertical'])   ?? 0,
    );
  }
  return EdgeInsets.only(
    left:   parseNum(d['left'])   ?? 0,
    top:    parseNum(d['top'])    ?? 0,
    right:  parseNum(d['right'])  ?? 0,
    bottom: parseNum(d['bottom']) ?? 0,
  );
}

Clip? parseClip(dynamic v) {
  if (v == null) return null;
  const map = {
    'none': Clip.none,
    'hardEdge': Clip.hardEdge,
    'antiAlias': Clip.antiAlias,
    'antiAliasWithSaveLayer': Clip.antiAliasWithSaveLayer,
  };
  return map[v.toString()];
}

FontWeight? parseFontWeight(dynamic v) {
  if (v == null) return null;
  const map = {
    'normal': FontWeight.normal, 'bold': FontWeight.bold,
    'w100': FontWeight.w100, 'w200': FontWeight.w200, 'w300': FontWeight.w300,
    'w400': FontWeight.w400, 'w500': FontWeight.w500, 'w600': FontWeight.w600,
    'w700': FontWeight.w700, 'w800': FontWeight.w800, 'w900': FontWeight.w900,
  };
  return map[v.toString()];
}

TextDecoration? parseTextDecoration(dynamic v) {
  if (v == null) return null;
  const map = {
    'none': TextDecoration.none,
    'underline': TextDecoration.underline,
    'lineThrough': TextDecoration.lineThrough,
    'overline': TextDecoration.overline,
  };
  return map[v.toString()];
}

Alignment? parseAlignment(dynamic v) {
  if (v == null) return null;
  const map = {
    'topLeft': Alignment.topLeft,       'topCenter': Alignment.topCenter,
    'topRight': Alignment.topRight,     'centerLeft': Alignment.centerLeft,
    'center': Alignment.center,         'centerRight': Alignment.centerRight,
    'bottomLeft': Alignment.bottomLeft, 'bottomCenter': Alignment.bottomCenter,
    'bottomRight': Alignment.bottomRight,
  };
  return map[v.toString()];
}

TabAlignment? parseTabAlignment(dynamic v) {
  if (v == null) return null;
  const map = {
    'start': TabAlignment.start, 'startOffset': TabAlignment.startOffset,
    'fill': TabAlignment.fill,   'center': TabAlignment.center,
  };
  return map[v.toString()];
}

double? parseNum(dynamic v) => (v as num?)?.toDouble();
