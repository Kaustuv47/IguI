import 'dart:io';
import 'dart:ui' show PointMode;
import 'package:flutter/material.dart' hide ActionDispatcher;
import '../../parser/helpers.dart';
import '../../parser/icon_map.dart';
import '../action/action_dispatcher.dart';

/// Entry point — builds the scaffold body from the top-level `"body"` JSON key.
Widget buildBody(dynamic v) {
  if (v == null) return const SizedBox.expand();
  return buildWidget(v);
}

/// Recursive widget dispatcher — resolves `"type"` and delegates.
Widget buildWidget(dynamic v) {
  if (v == null) return const SizedBox.shrink();
  final d = v as Map<String, dynamic>;
  switch (d['type'] as String? ?? '') {
    case 'text':          return _buildText(d);
    case 'richText':      return _JsonRichText(d);
    case 'selectionArea': return _buildSelectionArea(d);
    case 'markdown':      return _JsonMarkdown(d);
    case 'container': return _buildContainer(d);
    case 'column':    return _buildColumn(d);
    case 'row':       return _buildRow(d);
    case 'icon':      return _buildIcon(d);
    case 'image':     return _buildImage(d);
    case 'expanded':  return _buildExpanded(d);
    case 'listView':  return _buildListView(d);
    case 'gridView':  return _buildGridView(d);
    case 'button':    return _JsonButton(d);
    case 'card':            return _buildCard(d);
    case 'divider':         return _buildDivider(d, vertical: false);
    case 'verticalDivider': return _buildDivider(d, vertical: true);
    case 'stack':           return _buildStack(d);
    case 'positioned':      return _buildPositioned(d);
    case 'wrap':            return _buildWrap(d);
    case 'chip':            return _JsonChip(d);
    case 'progressIndicator': return _buildProgressIndicator(d);
    case 'badge':             return _buildBadge(d);
    case 'textField':         return _JsonTextField(d);
    case 'switch':            return _JsonSwitch(d);
    case 'slider':            return _JsonSlider(d);
    case 'checkbox':          return _JsonCheckbox(d);
    case 'radio':             return _JsonRadio(d);
    case 'dropdown':          return _JsonDropdown(d);
    case 'listTile':          return _JsonListTile(d);
    case 'tooltip':           return _buildTooltip(d);
    case 'aspectRatio':       return _buildAspectRatio(d);
    case 'fittedBox':         return _buildFittedBox(d);
    case 'gestureDetector':   return _JsonGestureDetector(d);
    case 'inkWell':           return _JsonInkWell(d);
    case 'popupMenu':         return _JsonPopupMenu(d);
    case 'tabBar':            return _JsonTabBar(d);
    case 'pageView':          return _JsonPageView(d);
    case 'expansionTile':     return _JsonExpansionTile(d);
    case 'stepper':           return _JsonStepper(d);
    case 'colorPicker':           return _JsonColorPicker(d);
    case 'animatedContainer':     return _buildAnimatedContainer(d);
    case 'animatedOpacity':       return _buildAnimatedOpacity(d);
    case 'animatedSwitcher':      return _buildAnimatedSwitcher(d);
    case 'animatedSize':          return _buildAnimatedSize(d);
    case 'customPaint':           return _buildCustomPaint(d);
    case 'filePicker':        return _JsonFilePicker(d);
    case 'spacer':    return Spacer(flex: (d['flex'] as num?)?.toInt() ?? 1);
    case 'sizedBox':
      return SizedBox(
        width:  parseNum(d['width']),
        height: parseNum(d['height']),
        child:  d['child'] != null ? buildWidget(d['child']) : null,
      );
    default: return const SizedBox.shrink();
  }
}

// ── Text ─────────────────────────────────────────────────────────────────────

Widget _buildText(Map<String, dynamic> d) {
  return Text(
    d['value']?.toString() ?? '',
    style:     parseTextStyle(d['style']),
    textAlign: _parseTextAlign(d['textAlign']),
    maxLines:  (d['maxLines'] as num?)?.toInt(),
    overflow:  _parseOverflow(d['overflow']),
    softWrap:  d['softWrap'] as bool?,
  );
}

// ── RichText ─────────────────────────────────────────────────────────────────

class _JsonRichText extends StatefulWidget {
  final Map<String, dynamic> d;
  const _JsonRichText(this.d);
  @override
  State<_JsonRichText> createState() => _JsonRichTextState();
}

class _JsonRichTextState extends State<_JsonRichText> {
  final List<GestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) r.dispose();
    super.dispose();
  }

  TextSpan _buildSpan(Map<String, dynamic> s, ActionCallback? dispatch) {
    final rawAction = s['action'] as Map<String, dynamic>?;
    TapGestureRecognizer? recognizer;
    if (rawAction != null && dispatch != null) {
      recognizer = TapGestureRecognizer()..onTap = () => dispatch(rawAction);
      _recognizers.add(recognizer);
    }
    final rawChildren = s['spans'] as List<dynamic>?;
    return TextSpan(
      text:       s['text'] as String?,
      style:      parseTextStyle(s['style'] as Map<String, dynamic>?),
      recognizer: recognizer,
      children:   rawChildren
          ?.map((c) => _buildSpan(c as Map<String, dynamic>, dispatch))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dispatch = ActionDispatcher.of(context);
    for (final r in _recognizers) r.dispose();
    _recognizers.clear();

    final rawSpans = (widget.d['spans'] as List<dynamic>?) ?? [];
    final children = rawSpans
        .map((s) => _buildSpan(s as Map<String, dynamic>, dispatch))
        .toList();

    return RichText(
      text: TextSpan(
        style:    parseTextStyle(widget.d['style'] as Map<String, dynamic>?),
        children: children,
      ),
      textAlign:  _parseTextAlign(widget.d['textAlign']) ?? TextAlign.start,
      maxLines:   (widget.d['maxLines'] as num?)?.toInt(),
      overflow:   _parseOverflow(widget.d['overflow']) ?? TextOverflow.clip,
      softWrap:   widget.d['softWrap'] as bool? ?? true,
    );
  }
}

// ── SelectionArea ────────────────────────────────────────────────────────────

Widget _buildSelectionArea(Map<String, dynamic> d) {
  final child = d['child'] != null ? buildWidget(d['child']) : const SizedBox.shrink();
  return SelectionArea(child: child);
}

// ── Markdown ─────────────────────────────────────────────────────────────────

enum _MdType { heading, paragraph, codeBlock, blockquote, bulletList, orderedList, hRule }

class _MdBlock {
  final _MdType        type;
  final String         text;
  final int            level;
  final List<String>   items;
  final String?        lang;
  _MdBlock.heading(this.level, this.text)  : type = _MdType.heading,      items = const [], lang = null;
  _MdBlock.paragraph(this.text)            : type = _MdType.paragraph,    level = 0, items = const [], lang = null;
  _MdBlock.code(String code, this.lang)    : type = _MdType.codeBlock,    text = code,  level = 0, items = const [];
  _MdBlock.quote(this.text)               : type = _MdType.blockquote,   level = 0, items = const [], lang = null;
  _MdBlock.bullets(this.items)            : type = _MdType.bulletList,   text = '', level = 0, lang = null;
  _MdBlock.ordered(this.items)            : type = _MdType.orderedList,  text = '', level = 0, lang = null;
  _MdBlock.hRule()                        : type = _MdType.hRule,        text = '', level = 0, items = const [], lang = null;
}

class _JsonMarkdown extends StatefulWidget {
  final Map<String, dynamic> d;
  const _JsonMarkdown(this.d);
  @override
  State<_JsonMarkdown> createState() => _JsonMarkdownState();
}

class _JsonMarkdownState extends State<_JsonMarkdown> {
  List<GestureRecognizer> _recognizers = [];
  ActionCallback? _dispatch;
  Color _linkColor        = const Color(0xFF4ADE80);
  Color _codeColor        = const Color(0xFF7C83FD);
  Color _codeBg           = const Color(0xFF12122A);
  String? _linkStateKey;
  Map<String, dynamic>? _onLinkTap;

  @override
  void dispose() {
    for (final r in _recognizers) r.dispose();
    super.dispose();
  }

  void _handleLink(String url) {
    if (_linkStateKey != null) {
      _dispatch?.call({'type': 'setState', 'set': {_linkStateKey!: url}});
    }
    if (_onLinkTap != null) _dispatch?.call(_onLinkTap!);
  }

  // ── Block parser ─────────────────────────────────────────────────────────

  static final _reHeading  = RegExp(r'^(#{1,6})\s+(.+)$');
  static final _reHRule    = RegExp(r'^(-{3,}|\*{3,}_{3,})$');
  static final _reBullet   = RegExp(r'^\s*[-*+] ');
  static final _reOrdered  = RegExp(r'^\s*\d+\. ');
  static final _reQuote    = RegExp(r'^\s*>');

  List<_MdBlock> _parse(String src) {
    final lines  = src.split('\n');
    final blocks = <_MdBlock>[];
    int i = 0;

    while (i < lines.length) {
      final raw  = lines[i];
      final line = raw.trim();

      if (line.isEmpty) { i++; continue; }

      // Heading
      final hm = _reHeading.firstMatch(line);
      if (hm != null) {
        blocks.add(_MdBlock.heading(hm.group(1)!.length, hm.group(2)!));
        i++; continue;
      }

      // Horizontal rule
      if (_reHRule.hasMatch(line)) {
        blocks.add(_MdBlock.hRule());
        i++; continue;
      }

      // Fenced code block
      if (raw.startsWith('```')) {
        final lang = raw.substring(3).trim();
        final code = <String>[];
        i++;
        while (i < lines.length && !lines[i].trimLeft().startsWith('```')) {
          code.add(lines[i]); i++;
        }
        if (i < lines.length) i++;
        blocks.add(_MdBlock.code(code.join('\n'), lang.isEmpty ? null : lang));
        continue;
      }

      // Blockquote
      if (_reQuote.hasMatch(line)) {
        final qlines = <String>[];
        while (i < lines.length && _reQuote.hasMatch(lines[i].trimLeft())) {
          final l = lines[i].trimLeft();
          qlines.add(l.startsWith('> ') ? l.substring(2) : l.substring(1));
          i++;
        }
        blocks.add(_MdBlock.quote(qlines.join(' ')));
        continue;
      }

      // Bullet list
      if (_reBullet.hasMatch(line)) {
        final items = <String>[];
        while (i < lines.length && _reBullet.hasMatch(lines[i])) {
          items.add(lines[i].replaceFirst(_reBullet, '')); i++;
        }
        blocks.add(_MdBlock.bullets(items));
        continue;
      }

      // Ordered list
      if (_reOrdered.hasMatch(line)) {
        final items = <String>[];
        while (i < lines.length && _reOrdered.hasMatch(lines[i])) {
          items.add(lines[i].replaceFirst(_reOrdered, '')); i++;
        }
        blocks.add(_MdBlock.ordered(items));
        continue;
      }

      // Paragraph — accumulate until blank or block-level marker
      final para = <String>[];
      while (i < lines.length) {
        final l = lines[i]; final lt = l.trim();
        if (lt.isEmpty) break;
        if (_reHeading.hasMatch(lt) || _reHRule.hasMatch(lt)) break;
        if (l.startsWith('```') || _reQuote.hasMatch(lt)) break;
        if (_reBullet.hasMatch(lt) || _reOrdered.hasMatch(lt)) break;
        para.add(l); i++;
      }
      if (para.isNotEmpty) blocks.add(_MdBlock.paragraph(para.join(' ')));
    }

    return blocks;
  }

  // ── Inline parser ─────────────────────────────────────────────────────────

  static final _inlineRe = RegExp(
    r'\*\*\*(.+?)\*\*\*'       // 1 bold+italic ***
    r'|___(.+?)___'             // 2 bold+italic ___
    r'|\*\*(.+?)\*\*'           // 3 bold **
    r'|__(.+?)__'               // 4 bold __
    r'|\*(.+?)\*'               // 5 italic *
    r'|`(.+?)`'                 // 6 inline code
    r'|~~(.+?)~~'               // 7 strikethrough
    r'|\[([^\]]+)\]\(([^)]+)\)',// 8,9 link
    dotAll: false,
  );

  List<InlineSpan> _inline(String text, TextStyle base) {
    final spans = <InlineSpan>[];
    int pos = 0;
    for (final m in _inlineRe.allMatches(text)) {
      if (m.start > pos) {
        spans.add(TextSpan(text: text.substring(pos, m.start), style: base));
      }
      if (m.group(1) != null || m.group(2) != null) {
        spans.add(TextSpan(
          text: (m.group(1) ?? m.group(2))!,
          style: base.copyWith(fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
        ));
      } else if (m.group(3) != null || m.group(4) != null) {
        spans.add(TextSpan(
          text: (m.group(3) ?? m.group(4))!,
          style: base.copyWith(fontWeight: FontWeight.bold),
        ));
      } else if (m.group(5) != null) {
        spans.add(TextSpan(text: m.group(5)!, style: base.copyWith(fontStyle: FontStyle.italic)));
      } else if (m.group(6) != null) {
        spans.add(TextSpan(
          text: m.group(6)!,
          style: base.copyWith(
            fontFamily:      'monospace',
            color:           _codeColor,
            backgroundColor: _codeBg,
            fontSize:        (base.fontSize ?? 14) * 0.88,
          ),
        ));
      } else if (m.group(7) != null) {
        spans.add(TextSpan(
          text: m.group(7)!,
          style: base.copyWith(decoration: TextDecoration.lineThrough),
        ));
      } else if (m.group(8) != null && m.group(9) != null) {
        final url = m.group(9)!;
        final rec = TapGestureRecognizer()..onTap = () => _handleLink(url);
        _recognizers.add(rec);
        spans.add(TextSpan(
          text:       m.group(8)!,
          style:      base.copyWith(color: _linkColor, decoration: TextDecoration.underline),
          recognizer: rec,
        ));
      }
      pos = m.end;
    }
    if (pos < text.length) {
      spans.add(TextSpan(text: text.substring(pos), style: base));
    }
    return spans;
  }

  // ── Block renderers ───────────────────────────────────────────────────────

  Widget _richLine(String text, TextStyle style) =>
      RichText(text: TextSpan(children: _inline(text, style)), softWrap: true);

  Widget _renderBlock(
    _MdBlock b,
    TextStyle base,
    List<double> hSizes,
    Color quoteColor,
    Color quoteBorder,
    double itemSpacing,
  ) {
    switch (b.type) {
      case _MdType.heading:
        final sz = hSizes[b.level.clamp(1, 6) - 1];
        final wt = b.level <= 2 ? FontWeight.w700 : FontWeight.w600;
        return _richLine(b.text, base.copyWith(fontSize: sz, fontWeight: wt, height: 1.3));

      case _MdType.paragraph:
        return _richLine(b.text, base);

      case _MdType.hRule:
        return Divider(color: quoteBorder, thickness: 1, height: 1);

      case _MdType.codeBlock:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: _codeBg, borderRadius: BorderRadius.circular(8)),
          child: SelectionArea(
            child: Text(
              b.text,
              style: TextStyle(fontFamily: 'monospace', color: _codeColor, fontSize: 13, height: 1.5),
            ),
          ),
        );

      case _MdType.blockquote:
        final qStyle = base.copyWith(color: quoteColor, fontStyle: FontStyle.italic);
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 3,
                decoration: BoxDecoration(
                  color: quoteBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _richLine(b.text, qStyle)),
            ],
          ),
        );

      case _MdType.bulletList:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int n = 0; n < b.items.length; n++) ...[
              if (n > 0) SizedBox(height: itemSpacing),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: base),
                  Expanded(child: _richLine(b.items[n], base)),
                ],
              ),
            ],
          ],
        );

      case _MdType.orderedList:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int n = 0; n < b.items.length; n++) ...[
              if (n > 0) SizedBox(height: itemSpacing),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${n + 1}. ', style: base.copyWith(fontWeight: FontWeight.w600)),
                  Expanded(child: _richLine(b.items[n], base)),
                ],
              ),
            ],
          ],
        );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    _dispatch = ActionDispatcher.of(context);
    for (final r in _recognizers) r.dispose();
    _recognizers = [];

    final d = widget.d;
    _linkColor    = parseColor(d['linkColor'])        ?? const Color(0xFF4ADE80);
    _codeColor    = parseColor(d['codeColor'])        ?? const Color(0xFF7C83FD);
    _codeBg       = parseColor(d['codeBackground'])   ?? const Color(0xFF12122A);
    _linkStateKey = d['linkStateKey']  as String?;
    _onLinkTap    = d['onLinkTap']     as Map<String, dynamic>?;

    final baseColor    = parseColor(d['color'])       ?? const Color(0xFFCCCCEE);
    final fontSize     = parseNum(d['fontSize'])      ?? 15.0;
    final lineHeight   = parseNum(d['lineHeight'])    ?? 1.65;
    final blockSpacing = parseNum(d['blockSpacing'])  ?? 10.0;
    final itemSpacing  = parseNum(d['itemSpacing'])   ?? 4.0;
    final quoteColor   = parseColor(d['quoteColor'])  ?? const Color(0xFF8888BB);
    final quoteBorder  = parseColor(d['quoteBorderColor']) ?? const Color(0xFF4A4A6A);

    final hSizes = [
      parseNum(d['h1Size']) ?? fontSize * 2.0,
      parseNum(d['h2Size']) ?? fontSize * 1.6,
      parseNum(d['h3Size']) ?? fontSize * 1.3,
      parseNum(d['h4Size']) ?? fontSize * 1.1,
      parseNum(d['h5Size']) ?? fontSize,
      parseNum(d['h6Size']) ?? fontSize * 0.9,
    ];

    final base = TextStyle(color: baseColor, fontSize: fontSize, height: lineHeight);

    final src    = d['value']?.toString() ?? '';
    final blocks = _parse(src);

    final children = <Widget>[];
    for (int i = 0; i < blocks.length; i++) {
      if (i > 0) children.add(SizedBox(height: blockSpacing));
      children.add(_renderBlock(blocks[i], base, hSizes, quoteColor, quoteBorder, itemSpacing));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize:       MainAxisSize.min,
      children:           children,
    );
  }
}

// ── Icon ─────────────────────────────────────────────────────────────────────

Widget _buildIcon(Map<String, dynamic> d) {
  final iconData = parseIconData(d['icon']);
  if (iconData == null) return const SizedBox.shrink();
  return Icon(
    iconData,
    color: parseColor(d['color']),
    size:  parseNum(d['size']),
  );
}

// ── Image ────────────────────────────────────────────────────────────────────

Widget _buildImage(Map<String, dynamic> d) {
  final src        = d['src'] as String? ?? '';
  final sourceType = d['sourceType'] as String? ?? 'network';
  final fit        = _parseBoxFit(d['fit']);
  final width      = parseNum(d['width']);
  final height     = parseNum(d['height']);
  final alignment  = parseAlignment(d['alignment']) ?? Alignment.center;
  final color      = parseColor(d['color']);
  final opacity    = parseNum(d['opacity']);

  ImageProvider provider;
  switch (sourceType) {
    case 'asset':
      provider = AssetImage(src);
    case 'file':
      provider = FileImage(File(src));
    default:
      provider = NetworkImage(src);
  }

  Widget image = Image(
    image:       provider,
    fit:         fit,
    width:       width,
    height:      height,
    alignment:   alignment,
    color:       opacity != null ? Colors.white.withValues(alpha: opacity) : color,
    colorBlendMode: opacity != null ? BlendMode.modulate : (color != null ? BlendMode.srcATop : null),
    errorBuilder: (_, __, ___) => _imagePlaceholder(width, height),
  );

  final radius = parseNum(d['borderRadius']);
  if (radius != null && radius > 0) {
    image = ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  } else if (d['circle'] == true) {
    image = ClipOval(child: image);
  }

  return image;
}

Widget _imagePlaceholder(double? width, double? height) {
  return Container(
    width: width,
    height: height ?? 120,
    color: const Color(0xFF1E1E38),
    child: const Center(
      child: Icon(Icons.broken_image_outlined, color: Color(0xFF5555AA), size: 32),
    ),
  );
}

BoxFit? _parseBoxFit(dynamic v) {
  const map = {
    'fill':      BoxFit.fill,
    'contain':   BoxFit.contain,
    'cover':     BoxFit.cover,
    'fitWidth':  BoxFit.fitWidth,
    'fitHeight': BoxFit.fitHeight,
    'none':      BoxFit.none,
    'scaleDown': BoxFit.scaleDown,
  };
  return map[v?.toString()];
}

// ── Container ────────────────────────────────────────────────────────────────

Widget _buildContainer(Map<String, dynamic> d) {
  final decorData = d['decoration'] as Map<String, dynamic>?;
  final child     = d['child'] != null ? buildWidget(d['child']) : null;

  BoxDecoration? decoration;
  Color? plainColor;

  if (decorData != null) {
    decoration = _parseBoxDecoration(decorData);
  } else if (d['color'] != null) {
    plainColor = parseColor(d['color']);
  }

  Widget container = Container(
    width:       parseNum(d['width']),
    height:      parseNum(d['height']),
    color:       decoration == null ? plainColor : null,
    decoration:  decoration,
    padding:     parseEdgeInsets(d['padding']),
    margin:      parseEdgeInsets(d['margin']),
    alignment:   parseAlignment(d['alignment']),
    clipBehavior: parseClip(d['clipBehavior']) ?? Clip.none,
    child: child,
  );

  return container;
}

BoxDecoration _parseBoxDecoration(Map<String, dynamic> d) {
  final radius = parseNum(d['borderRadius']);
  BorderRadius? borderRadius;
  if (d['borderRadiusOnly'] != null) {
    final br = d['borderRadiusOnly'] as Map<String, dynamic>;
    borderRadius = BorderRadius.only(
      topLeft:     Radius.circular(parseNum(br['topLeft'])     ?? 0),
      topRight:    Radius.circular(parseNum(br['topRight'])    ?? 0),
      bottomLeft:  Radius.circular(parseNum(br['bottomLeft'])  ?? 0),
      bottomRight: Radius.circular(parseNum(br['bottomRight']) ?? 0),
    );
  } else if (radius != null) {
    borderRadius = BorderRadius.circular(radius);
  }

  BoxBorder? border;
  if (d['borderColor'] != null) {
    border = Border.all(
      color: parseColor(d['borderColor'])!,
      width: parseNum(d['borderWidth']) ?? 1.0,
    );
  }

  List<BoxShadow>? shadows;
  if (d['boxShadow'] != null) {
    shadows = (d['boxShadow'] as List<dynamic>).map((s) {
      final sm = s as Map<String, dynamic>;
      final offset = sm['offset'] as List<dynamic>?;
      return BoxShadow(
        color:      parseColor(sm['color']) ?? Colors.black,
        blurRadius: parseNum(sm['blurRadius']) ?? 0,
        spreadRadius: parseNum(sm['spreadRadius']) ?? 0,
        offset: offset != null
            ? Offset((offset[0] as num).toDouble(), (offset[1] as num).toDouble())
            : Offset.zero,
      );
    }).toList();
  }

  Gradient? gradient;
  if (d['gradient'] != null) {
    gradient = _parseGradient(d['gradient'] as Map<String, dynamic>);
  }

  return BoxDecoration(
    color:        gradient == null ? parseColor(d['color']) : null,
    gradient:     gradient,
    borderRadius: borderRadius,
    border:       border,
    boxShadow:    shadows,
    shape:        d['shape'] == 'circle' ? BoxShape.circle : BoxShape.rectangle,
  );
}

Gradient _parseGradient(Map<String, dynamic> d) {
  final colors = (d['colors'] as List<dynamic>)
      .map((c) => parseColor(c) ?? Colors.transparent)
      .toList();
  final stops = (d['stops'] as List<dynamic>?)
      ?.map((s) => (s as num).toDouble())
      .toList();

  if (d['type'] == 'radial') {
    return RadialGradient(colors: colors, stops: stops);
  }
  // linear (default)
  final begin = parseAlignment(d['begin']) ?? Alignment.topLeft;
  final end   = parseAlignment(d['end'])   ?? Alignment.bottomRight;
  return LinearGradient(colors: colors, stops: stops, begin: begin, end: end);
}

// ── Column ───────────────────────────────────────────────────────────────────

Widget _buildColumn(Map<String, dynamic> d) {
  final children = _buildChildren(d['children']);
  final padding  = parseEdgeInsets(d['padding']);

  Widget column = Column(
    mainAxisAlignment:  _parseMainAxis(d['mainAxisAlignment']),
    crossAxisAlignment: _parseCrossAxis(d['crossAxisAlignment']),
    mainAxisSize:       _parseMainAxisSize(d['mainAxisSize']),
    children: children,
  );

  if (padding != null) column = Padding(padding: padding, child: column);
  return _wrapScroll(column, d['scrollable'] as bool?);
}

// ── Row ──────────────────────────────────────────────────────────────────────

Widget _buildRow(Map<String, dynamic> d) {
  final children = _buildChildren(d['children']);
  final padding  = parseEdgeInsets(d['padding']);

  Widget row = Row(
    mainAxisAlignment:  _parseMainAxis(d['mainAxisAlignment']),
    crossAxisAlignment: _parseCrossAxis(d['crossAxisAlignment']),
    mainAxisSize:       _parseMainAxisSize(d['mainAxisSize']),
    children: children,
  );

  if (padding != null) row = Padding(padding: padding, child: row);
  return _wrapScroll(row, d['scrollable'] as bool?);
}

// ── Expanded ─────────────────────────────────────────────────────────────────

Widget _buildExpanded(Map<String, dynamic> d) {
  return Expanded(
    flex:  (d['flex'] as num?)?.toInt() ?? 1,
    child: d['child'] != null ? buildWidget(d['child']) : const SizedBox.shrink(),
  );
}

// ── ListView ─────────────────────────────────────────────────────────────────

Widget _buildListView(Map<String, dynamic> d) {
  final items    = (d['children'] as List<dynamic>?) ?? [];
  final padding  = parseEdgeInsets(d['padding']);
  final reverse  = d['reverse'] as bool? ?? false;
  final shrink   = d['shrinkWrap'] as bool? ?? false;
  final spacing  = parseNum(d['itemSpacing']) ?? 0.0;
  final scrollDir = d['scrollDirection'] == 'horizontal'
      ? Axis.horizontal
      : Axis.vertical;

  if (spacing > 0) {
    final widgets = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      widgets.add(buildWidget(items[i]));
      if (i < items.length - 1) {
        widgets.add(scrollDir == Axis.vertical
            ? SizedBox(height: spacing)
            : SizedBox(width: spacing));
      }
    }
    return ListView(
      padding:         padding,
      reverse:         reverse,
      shrinkWrap:      shrink,
      scrollDirection: scrollDir,
      children:        widgets,
    );
  }

  return ListView.builder(
    padding:         padding,
    reverse:         reverse,
    shrinkWrap:      shrink,
    scrollDirection: scrollDir,
    itemCount:       items.length,
    itemBuilder:     (_, i) => buildWidget(items[i]),
  );
}

// ── GridView ─────────────────────────────────────────────────────────────────

Widget _buildGridView(Map<String, dynamic> d) {
  final items     = (d['children'] as List<dynamic>?) ?? [];
  final padding   = parseEdgeInsets(d['padding']);
  final reverse   = d['reverse']    as bool? ?? false;
  final shrink    = d['shrinkWrap'] as bool? ?? false;
  final scrollDir = d['scrollDirection'] == 'horizontal'
      ? Axis.horizontal
      : Axis.vertical;

  final crossAxisCount    = (d['crossAxisCount']   as num?)?.toInt();
  final maxCrossAxisExtent = parseNum(d['maxCrossAxisExtent']);
  final mainAxisSpacing   = parseNum(d['mainAxisSpacing'])  ?? 0.0;
  final crossAxisSpacing  = parseNum(d['crossAxisSpacing']) ?? 0.0;
  final childAspectRatio  = parseNum(d['childAspectRatio']) ?? 1.0;
  final mainAxisExtent    = parseNum(d['mainAxisExtent']);

  SliverGridDelegate delegate;
  if (maxCrossAxisExtent != null) {
    delegate = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: maxCrossAxisExtent,
      mainAxisSpacing:    mainAxisSpacing,
      crossAxisSpacing:   crossAxisSpacing,
      childAspectRatio:   mainAxisExtent == null ? childAspectRatio : 1.0,
      mainAxisExtent:     mainAxisExtent,
    );
  } else {
    delegate = SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount:   crossAxisCount ?? 2,
      mainAxisSpacing:  mainAxisSpacing,
      crossAxisSpacing: crossAxisSpacing,
      childAspectRatio: mainAxisExtent == null ? childAspectRatio : 1.0,
      mainAxisExtent:   mainAxisExtent,
    );
  }

  return GridView.builder(
    padding:         padding,
    reverse:         reverse,
    shrinkWrap:      shrink,
    scrollDirection: scrollDir,
    gridDelegate:    delegate,
    itemCount:       items.length,
    itemBuilder:     (_, i) => buildWidget(items[i]),
  );
}

// ── FilePicker ────────────────────────────────────────────────────────────────

class _JsonFilePicker extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonFilePicker(this.d);

  @override
  Widget build(BuildContext context) {
    final dispatch     = ActionDispatcher.of(context);
    final stateKey     = d['stateKey'] as String?;
    final label        = d['label']        as String? ?? 'Choose file…';
    final currentPath  = d['value']?.toString() ?? '';
    final showPath     = d['showPath']     as bool? ?? true;
    final allowMultiple = d['allowMultiple'] as bool? ?? false;
    final selectFolder = d['selectFolder'] as bool? ?? false;
    final allowedTypes = (d['allowedTypes'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList() ?? [];
    final variant      = d['variant']     as String? ?? 'elevated';
    final buttonStyle  = _parseButtonStyle(d['buttonStyle'] as Map<String, dynamic>?);
    final iconName     = d['icon']        as String? ?? 'folder_open';
    final iconData     = parseIconData(iconName);
    final pathStyle    = parseTextStyle(d['pathStyle'] as Map<String, dynamic>?);
    final disabled     = d['enabled']     == false;

    Future<void> pick() async {
      final path = await osascriptPick(
        allowedTypes:  allowedTypes,
        allowMultiple: allowMultiple,
        selectFolder:  selectFolder,
      );
      if (path == null) return;
      if (stateKey != null) dispatch?.call({'type': 'setState', 'set': {stateKey: path}});
      final action = d['onSelected'] as Map<String, dynamic>?;
      if (action != null) dispatch?.call(action);
    }

    final button = iconData != null
        ? ElevatedButton.icon(
            onPressed: disabled ? null : pick,
            style:     buttonStyle,
            icon:      Icon(iconData),
            label:     Text(label),
          )
        : ElevatedButton(
            onPressed: disabled ? null : pick,
            style:     buttonStyle,
            child:     Text(label),
          );

    final styledButton = switch (variant) {
      'text'     => TextButton.icon(onPressed: disabled ? null : pick, icon: Icon(iconData ?? Icons.folder_open), label: Text(label), style: buttonStyle),
      'outlined' => OutlinedButton.icon(onPressed: disabled ? null : pick, icon: Icon(iconData ?? Icons.folder_open), label: Text(label), style: buttonStyle),
      'filled'   => FilledButton.icon(onPressed: disabled ? null : pick, icon: Icon(iconData ?? Icons.folder_open), label: Text(label), style: buttonStyle),
      _          => button,
    };

    if (!showPath || currentPath.isEmpty) return styledButton;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        styledButton,
        const SizedBox(height: 6),
        Text(
          currentPath,
          style: pathStyle ?? const TextStyle(fontSize: 12, color: Colors.grey),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Runs osascript to open the macOS file/folder chooser.
/// Returns the selected path(s) as a newline-joined string, or null on cancel.
Future<String?> osascriptPick({
  List<String> allowedTypes = const [],
  bool allowMultiple        = false,
  bool selectFolder         = false,
}) async {
  final StringBuffer sb = StringBuffer();
  if (selectFolder) {
    sb.write('POSIX path of (choose folder');
    if (allowMultiple) sb.write(' with multiple selections allowed');
    sb.write(')');
  } else {
    sb.write('POSIX path of (choose file');
    if (allowedTypes.isNotEmpty) {
      final types = allowedTypes.map((t) => '"$t"').join(', ');
      sb.write(' of type {$types}');
    }
    if (allowMultiple) sb.write(' with multiple selections allowed');
    sb.write(')');
  }

  try {
    final result = await Process.run('osascript', ['-e', sb.toString()]);
    if (result.exitCode != 0) return null; // user cancelled
    final out = result.stdout.toString().trim();
    if (out.isEmpty) return null;
    // Multiple selections come back as ", "-separated paths on macOS
    if (allowMultiple) {
      return out.split(', ').map((p) => p.trim()).join('\n');
    }
    return out;
  } catch (_) {
    return null;
  }
}

// ── CustomPaint ───────────────────────────────────────────────────────────────

Widget _buildCustomPaint(Map<String, dynamic> d) {
  final ops   = (d['operations'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
  final child = d['child'] != null ? buildWidget(d['child']) : null;
  final w     = parseNum(d['width']);
  final h     = parseNum(d['height']);

  Widget painter = CustomPaint(
    painter:          _JsonPainter(ops),
    foregroundPainter: d['foreground'] == true ? _JsonPainter(ops) : null,
    isComplex:         d['isComplex'] as bool? ?? false,
    willChange:        d['willChange'] as bool? ?? false,
    size:              (w != null && h != null) ? Size(w, h) : Size.zero,
    child:             child,
  );

  if (w != null || h != null) {
    painter = SizedBox(width: w, height: h, child: painter);
  }
  return painter;
}

class _JsonPainter extends CustomPainter {
  final List<Map<String, dynamic>> ops;
  _JsonPainter(this.ops);

  @override
  bool shouldRepaint(_JsonPainter old) => old.ops != ops;

  @override
  void paint(Canvas canvas, Size size) {
    for (final op in ops) {
      _drawOp(canvas, size, op);
    }
  }

  void _drawOp(Canvas canvas, Size size, Map<String, dynamic> op) {
    final type = op['op'] as String? ?? '';

    if (type == 'save') { canvas.save(); return; }
    if (type == 'restore') { canvas.restore(); return; }
    if (type == 'translate') {
      canvas.translate(_d(op['x']), _d(op['y']));
      return;
    }
    if (type == 'rotate') {
      canvas.rotate(_d(op['angle']));
      return;
    }
    if (type == 'scale') {
      canvas.scale(_d(op['sx']), op['sy'] != null ? _d(op['sy']) : null);
      return;
    }
    if (type == 'clipRect') {
      canvas.clipRect(_rect(op));
      return;
    }
    if (type == 'clipRRect') {
      canvas.clipRRect(_rrect(op));
      return;
    }

    if (type == 'path') {
      final paint = _paint(op);
      final path  = _buildPath(op['commands'] as List<dynamic>? ?? [], size);
      canvas.drawPath(path, paint);
      return;
    }

    if (type == 'text') {
      _drawText(canvas, op);
      return;
    }

    if (type == 'points') {
      final rawPts = op['points'] as List<dynamic>? ?? [];
      final pts = rawPts.map((p) {
        final pair = p as List<dynamic>;
        return Offset(_d(pair[0]), _d(pair[1]));
      }).toList();
      final mode = _parsePointMode(op['mode'] as String?);
      canvas.drawPoints(mode, pts, _paint(op));
      return;
    }

    final paint = _paint(op);
    switch (type) {
      case 'line':
        canvas.drawLine(
          Offset(_d(op['x1']), _d(op['y1'])),
          Offset(_d(op['x2']), _d(op['y2'])),
          paint,
        );
      case 'rect':
        canvas.drawRect(_rect(op), paint);
      case 'roundRect':
        canvas.drawRRect(_rrect(op), paint);
      case 'circle':
        canvas.drawCircle(Offset(_d(op['cx']), _d(op['cy'])), _d(op['radius']), paint);
      case 'oval':
        canvas.drawOval(_rect(op), paint);
      case 'arc':
        canvas.drawArc(
          _rect(op),
          _d(op['startAngle']),
          _d(op['sweepAngle']),
          op['useCenter'] as bool? ?? false,
          paint,
        );
      case 'color':
        canvas.drawColor(parseColor(op['color']) ?? Colors.transparent, BlendMode.srcOver);
    }
  }

  Paint _paint(Map<String, dynamic> op) {
    final style = op['style'] as String? ?? 'fill';
    return Paint()
      ..color       = parseColor(op['color']) ?? Colors.black
      ..style       = style == 'stroke' ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = _d(op['strokeWidth'] ?? 1.0)
      ..isAntiAlias = op['antiAlias'] as bool? ?? true
      ..strokeCap   = _parseStrokeCap(op['strokeCap'])
      ..strokeJoin  = _parseStrokeJoin(op['strokeJoin'])
      ..blendMode   = _parseBlendMode(op['blendMode']);
  }

  Path _buildPath(List<dynamic> commands, Size size) {
    final path = Path();
    for (final cmd in commands) {
      final c = cmd as Map<String, dynamic>;
      switch (c['cmd'] as String? ?? '') {
        case 'moveTo':
          path.moveTo(_d(c['x']), _d(c['y']));
        case 'lineTo':
          path.lineTo(_d(c['x']), _d(c['y']));
        case 'quadTo':
          path.quadraticBezierTo(_d(c['x1']), _d(c['y1']), _d(c['x']), _d(c['y']));
        case 'cubicTo':
          path.cubicTo(_d(c['x1']), _d(c['y1']), _d(c['x2']), _d(c['y2']), _d(c['x']), _d(c['y']));
        case 'arcTo':
          path.arcTo(
            Rect.fromLTWH(_d(c['x']), _d(c['y']), _d(c['width']), _d(c['height'])),
            _d(c['startAngle']), _d(c['sweepAngle']),
            c['forceMoveTo'] as bool? ?? false,
          );
        case 'close':
          path.close();
        case 'addRect':
          path.addRect(Rect.fromLTWH(_d(c['x']), _d(c['y']), _d(c['width']), _d(c['height'])));
        case 'addOval':
          path.addOval(Rect.fromLTWH(_d(c['x']), _d(c['y']), _d(c['width']), _d(c['height'])));
      }
    }
    return path;
  }

  void _drawText(Canvas canvas, Map<String, dynamic> op) {
    final value   = op['value']?.toString() ?? '';
    final color   = parseColor(op['color']) ?? Colors.white;
    final size    = _d(op['fontSize'] ?? 14.0);
    final weight  = parseFontWeight(op['fontWeight']) ?? FontWeight.normal;
    final span    = TextSpan(text: value, style: TextStyle(color: color, fontSize: size, fontWeight: weight));
    final painter = TextPainter(text: span, textDirection: TextDirection.ltr);
    painter.layout(maxWidth: _d(op['maxWidth'] ?? double.infinity));
    painter.paint(canvas, Offset(_d(op['x']), _d(op['y'])));
  }

  Rect _rect(Map<String, dynamic> op) =>
      Rect.fromLTWH(_d(op['x']), _d(op['y']), _d(op['width']), _d(op['height']));

  RRect _rrect(Map<String, dynamic> op) => RRect.fromRectAndRadius(
        _rect(op),
        Radius.circular(_d(op['radius'] ?? 0.0)),
      );

  double _d(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  StrokeCap _parseStrokeCap(dynamic v) => const {
    'round': StrokeCap.round, 'square': StrokeCap.square,
  }[v?.toString()] ?? StrokeCap.butt;

  StrokeJoin _parseStrokeJoin(dynamic v) => const {
    'round': StrokeJoin.round, 'bevel': StrokeJoin.bevel,
  }[v?.toString()] ?? StrokeJoin.miter;

  BlendMode _parseBlendMode(dynamic v) => const {
    'srcOver': BlendMode.srcOver, 'multiply': BlendMode.multiply,
    'screen':  BlendMode.screen,  'overlay':  BlendMode.overlay,
    'darken':  BlendMode.darken,  'lighten':  BlendMode.lighten,
    'clear':   BlendMode.clear,   'dst':      BlendMode.dst,
    'xor':     BlendMode.xor,
  }[v?.toString()] ?? BlendMode.srcOver;

  PointMode _parsePointMode(String? v) => const {
    'lines':   PointMode.lines,
    'polygon': PointMode.polygon,
  }[v] ?? PointMode.points;
}

// ── Animated Widgets ──────────────────────────────────────────────────────────

Widget _buildAnimatedContainer(Map<String, dynamic> d) {
  final duration     = _parseDuration(d['duration']);
  final curve        = _parseCurve(d['curve']);
  final decorData    = d['decoration'] as Map<String, dynamic>?;
  final child        = d['child'] != null ? buildWidget(d['child']) : null;

  BoxDecoration? decoration;
  Color? plainColor;
  if (decorData != null) {
    decoration = _parseBoxDecoration(decorData);
  } else if (d['color'] != null) {
    plainColor = parseColor(d['color']);
  }

  return AnimatedContainer(
    duration:     duration,
    curve:        curve,
    width:        parseNum(d['width']),
    height:       parseNum(d['height']),
    color:        decoration == null ? plainColor : null,
    decoration:   decoration,
    padding:      parseEdgeInsets(d['padding']),
    margin:       parseEdgeInsets(d['margin']),
    alignment:    parseAlignment(d['alignment']),
    clipBehavior: parseClip(d['clipBehavior']) ?? Clip.none,
    child:        child,
  );
}

Widget _buildAnimatedOpacity(Map<String, dynamic> d) {
  final raw = d['opacity'];
  final opacity = (raw is num
          ? raw.toDouble()
          : double.tryParse(raw?.toString() ?? ''))
      ?.clamp(0.0, 1.0) ?? 1.0;

  return AnimatedOpacity(
    opacity:  opacity,
    duration: _parseDuration(d['duration']),
    curve:    _parseCurve(d['curve']),
    child:    d['child'] != null ? buildWidget(d['child']) : null,
  );
}

Widget _buildAnimatedSwitcher(Map<String, dynamic> d) {
  final child       = d['child'] != null ? buildWidget(d['child']) : const SizedBox.shrink();
  final duration    = _parseDuration(d['duration']);
  final reverseDur  = d['reverseDuration'] != null ? _parseDuration(d['reverseDuration']) : null;
  final transition  = _parseSwitcherTransition(d['transition'] as String? ?? 'fade');

  // Key on the child makes AnimatedSwitcher detect when content logically changed.
  // JSON authors set "key" on the child, or it uses the widget type automatically.
  return AnimatedSwitcher(
    duration:          duration,
    reverseDuration:   reverseDur,
    switchInCurve:     _parseCurve(d['switchInCurve'] ?? d['curve']),
    switchOutCurve:    _parseCurve(d['switchOutCurve'] ?? d['curve']),
    transitionBuilder: transition,
    layoutBuilder:     (current, prev) => Stack(
      alignment: parseAlignment(d['alignment']) ?? Alignment.center,
      children:  [...prev, if (current != null) current],
    ),
    child: child,
  );
}

Widget _buildAnimatedSize(Map<String, dynamic> d) {
  return AnimatedSize(
    duration:      _parseDuration(d['duration']),
    reverseDuration: d['reverseDuration'] != null ? _parseDuration(d['reverseDuration']) : null,
    curve:         _parseCurve(d['curve']),
    alignment:     parseAlignment(d['alignment']) ?? Alignment.center,
    clipBehavior:  parseClip(d['clipBehavior']) ?? Clip.hardEdge,
    child: d['child'] != null ? buildWidget(d['child']) : null,
  );
}

Duration _parseDuration(dynamic v) {
  final ms = v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 300;
  return Duration(milliseconds: ms);
}

Curve _parseCurve(dynamic v) {
  const map = <String, Curve>{
    'linear':          Curves.linear,
    'decelerate':      Curves.decelerate,
    'ease':            Curves.ease,
    'easeIn':          Curves.easeIn,
    'easeOut':         Curves.easeOut,
    'easeInOut':       Curves.easeInOut,
    'easeInBack':      Curves.easeInBack,
    'easeOutBack':     Curves.easeOutBack,
    'easeInOutBack':   Curves.easeInOutBack,
    'bounceIn':        Curves.bounceIn,
    'bounceOut':       Curves.bounceOut,
    'bounceInOut':     Curves.bounceInOut,
    'elasticIn':       Curves.elasticIn,
    'elasticOut':      Curves.elasticOut,
    'fastOutSlowIn':   Curves.fastOutSlowIn,
    'slowMiddle':      Curves.slowMiddle,
  };
  return map[v?.toString()] ?? Curves.easeInOut;
}

AnimatedSwitcherTransitionBuilder _parseSwitcherTransition(String type) {
  switch (type) {
    case 'scale':
      return (child, anim) => ScaleTransition(scale: anim, child: child);
    case 'slideLeft':
      return (child, anim) => SlideTransition(
            position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(anim),
            child: child);
    case 'slideRight':
      return (child, anim) => SlideTransition(
            position: Tween(begin: const Offset(-1, 0), end: Offset.zero).animate(anim),
            child: child);
    case 'slideUp':
      return (child, anim) => SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(anim),
            child: child);
    case 'slideDown':
      return (child, anim) => SlideTransition(
            position: Tween(begin: const Offset(0, -1), end: Offset.zero).animate(anim),
            child: child);
    case 'rotation':
      return (child, anim) => RotationTransition(turns: anim, child: child);
    default: // fade
      return AnimatedSwitcher.defaultTransitionBuilder;
  }
}

// ── ColorPicker ───────────────────────────────────────────────────────────────

class _JsonColorPicker extends StatefulWidget {
  final Map<String, dynamic> d;
  const _JsonColorPicker(this.d);

  @override
  State<_JsonColorPicker> createState() => _JsonColorPickerState();
}

class _JsonColorPickerState extends State<_JsonColorPicker> {
  late final TextEditingController _hexCtrl;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _hexCtrl = TextEditingController(text: _currentHex);
    _focus   = FocusNode();
  }

  String get _currentHex {
    final v = widget.d['value']?.toString() ?? '#000000';
    return v.startsWith('#') ? v : '#$v';
  }

  @override
  void didUpdateWidget(_JsonColorPicker old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && _hexCtrl.text != _currentHex) {
      _hexCtrl.text = _currentHex;
    }
  }

  @override
  void dispose() {
    _hexCtrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _select(String hex, ActionCallback? dispatch, String? stateKey) {
    final normalized = hex.startsWith('#') ? hex : '#$hex';
    if (stateKey != null) {
      dispatch?.call({'type': 'setState', 'set': {stateKey: normalized}});
    }
    final action = widget.d['onChanged'] as Map<String, dynamic>?;
    if (action != null) dispatch?.call(action);
  }

  @override
  Widget build(BuildContext context) {
    final d        = widget.d;
    final dispatch = ActionDispatcher.of(context);
    final stateKey = d['stateKey'] as String?;
    final current  = parseColor(_currentHex);

    final rawColors = (d['colors'] as List<dynamic>?) ?? _defaultSwatches;
    final colors    = rawColors.map((c) => c.toString()).toList();

    final size              = parseNum(d['size'])      ?? 32.0;
    final spacing           = parseNum(d['spacing'])   ?? 8.0;
    final isCircle          = (d['shape'] as String?)  != 'square';
    final showHexInput      = d['showHexInput']  as bool? ?? false;
    final selectedBorder    = parseColor(d['selectedBorderColor']) ?? Colors.white;
    final selectedBorderW   = parseNum(d['selectedBorderWidth'])   ?? 2.0;
    final checkColor        = parseColor(d['checkColor']) ?? Colors.white;
    final showCheck         = d['showCheck'] as bool? ?? true;

    final swatches = colors.map((hex) {
      final color    = parseColor(hex) ?? Colors.grey;
      final isSelected = current != null &&
          color.r == current.r && color.g == current.g && color.b == current.b;

      Widget swatch = Container(
        width: size, height: size,
        decoration: BoxDecoration(
          color: color,
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : BorderRadius.circular(6),
          border: isSelected
              ? Border.all(color: selectedBorder, width: selectedBorderW)
              : null,
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4)],
        ),
        child: isSelected && showCheck
            ? Icon(Icons.check, size: size * 0.55, color: checkColor)
            : null,
      );

      return GestureDetector(
        onTap: () => _select(hex, dispatch, stateKey),
        child: swatch,
      );
    }).toList();

    final grid = Wrap(spacing: spacing, runSpacing: spacing, children: swatches);

    if (!showHexInput) return grid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        grid,
        SizedBox(height: spacing * 1.5),
        SizedBox(
          height: 40,
          child: TextField(
            controller: _hexCtrl,
            focusNode:  _focus,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border:      OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              hintText:    '#RRGGBB',
              prefixIcon:  current != null
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: Container(
                        width: 20, height: 20,
                        decoration: BoxDecoration(
                          color: current,
                          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
                          borderRadius: isCircle ? null : BorderRadius.circular(4),
                        ),
                      ),
                    )
                  : null,
              isDense: true,
            ),
            onSubmitted: (v) {
              final trimmed = v.trim();
              if (parseColor(trimmed) != null) _select(trimmed, dispatch, stateKey);
            },
          ),
        ),
      ],
    );
  }
}

const List<String> _defaultSwatches = [
  '#F44336', '#E91E63', '#9C27B0', '#673AB7',
  '#3F51B5', '#2196F3', '#03A9F4', '#00BCD4',
  '#009688', '#4CAF50', '#8BC34A', '#CDDC39',
  '#FFC107', '#FF9800', '#FF5722', '#795548',
  '#607D8B', '#9E9E9E', '#000000', '#FFFFFF',
];

// ── Stepper ───────────────────────────────────────────────────────────────────

class _JsonStepper extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonStepper(this.d);

  @override
  Widget build(BuildContext context) {
    final dispatch   = ActionDispatcher.of(context);
    final stateKey   = d['stateKey'] as String?;
    final rawCurrent = d['currentStep'];
    final current    = (rawCurrent is num
            ? rawCurrent.toInt()
            : int.tryParse(rawCurrent?.toString() ?? ''))
        ?? 0;

    final rawSteps = (d['steps'] as List<dynamic>?) ?? [];
    final stepCount = rawSteps.length;
    final safeCurrent = current.clamp(0, stepCount > 0 ? stepCount - 1 : 0);

    final steps = rawSteps.map((e) {
      final s = e as Map<String, dynamic>;

      final titleWidget = s['title'] is Map
          ? buildWidget(s['title'])
          : Text(s['title']?.toString() ?? '',
              style: parseTextStyle(s['titleStyle'] as Map<String, dynamic>?));

      final subtitleWidget = s['subtitle'] == null
          ? null
          : s['subtitle'] is Map
              ? buildWidget(s['subtitle'])
              : Text(s['subtitle'].toString(),
                  style: parseTextStyle(s['subtitleStyle'] as Map<String, dynamic>?));

      return Step(
        title:    titleWidget,
        subtitle: subtitleWidget,
        content:  s['content'] != null ? buildWidget(s['content']) : const SizedBox.shrink(),
        isActive: _parseBool(s['isActive'] ?? true),
        state:    _parseStepState(s['state']),
        stepStyle: s['stepStyle'] != null ? _parseStepStyle(s['stepStyle'] as Map<String, dynamic>) : null,
      );
    }).toList();

    final type = d['type'] == 'horizontal'
        ? StepperType.horizontal
        : StepperType.vertical;

    final showControls    = d['showControls'] as bool? ?? true;
    final continueText    = d['continueText'] as String? ?? 'Continue';
    final cancelText      = d['cancelText']   as String? ?? 'Cancel';
    final continueStyle   = parseTextStyle(d['continueStyle']  as Map<String, dynamic>?);
    final cancelStyle     = parseTextStyle(d['cancelStyle']    as Map<String, dynamic>?);

    void advance(int delta) {
      final next = (safeCurrent + delta).clamp(0, stepCount - 1);
      if (stateKey != null) {
        dispatch?.call({'type': 'setState', 'set': {stateKey: next.toString()}});
      }
    }

    return Stepper(
      steps:       steps,
      currentStep: safeCurrent,
      type:        type,
      physics:     d['physics'] == 'never'
          ? const NeverScrollableScrollPhysics()
          : const ClampingScrollPhysics(),
      elevation:            parseNum(d['elevation']),
      margin:               parseEdgeInsets(d['margin']),
      connectorColor:       parseColor(d['connectorColor']) != null
          ? WidgetStateProperty.all(parseColor(d['connectorColor'])!)
          : null,
      connectorThickness:   parseNum(d['connectorThickness']),
      onStepTapped: (i) {
        if (stateKey != null) {
          dispatch?.call({'type': 'setState', 'set': {stateKey: i.toString()}});
        }
        final action = d['onStepTapped'] as Map<String, dynamic>?;
        if (action != null) dispatch?.call(action);
      },
      onStepContinue: () {
        advance(1);
        final action = d['onStepContinue'] as Map<String, dynamic>?;
        if (action != null) dispatch?.call(action);
      },
      onStepCancel: () {
        advance(-1);
        final action = d['onStepCancel'] as Map<String, dynamic>?;
        if (action != null) dispatch?.call(action);
      },
      controlsBuilder: !showControls
          ? (_, __) => const SizedBox.shrink()
          : (d['continueText'] != null || d['cancelText'] != null)
              ? (ctx, details) => Row(
                  children: [
                    TextButton(
                      onPressed: details.onStepContinue,
                      child: Text(continueText, style: continueStyle),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: details.onStepCancel,
                      child: Text(cancelText, style: cancelStyle),
                    ),
                  ],
                )
              : null,
    );
  }
}

StepState _parseStepState(dynamic v) {
  const map = {
    'indexed':  StepState.indexed,
    'editing':  StepState.editing,
    'complete': StepState.complete,
    'disabled': StepState.disabled,
    'error':    StepState.error,
  };
  return map[v?.toString()] ?? StepState.indexed;
}

StepStyle _parseStepStyle(Map<String, dynamic> d) {
  final radius = parseNum(d['borderRadius']);
  return StepStyle(
    color:          parseColor(d['color']),
    errorColor:     parseColor(d['errorColor']),
    connectorColor: parseColor(d['connectorColor']),
    indexStyle:     parseTextStyle(d['indexStyle'] as Map<String, dynamic>?),
    border:         d['borderColor'] != null
        ? Border.all(color: parseColor(d['borderColor'])!, width: parseNum(d['borderWidth']) ?? 1)
        : null,
    gradient:       null,
  );
}

// ── ExpansionTile ─────────────────────────────────────────────────────────────

class _JsonExpansionTile extends StatefulWidget {
  final Map<String, dynamic> d;
  const _JsonExpansionTile(this.d);

  @override
  State<_JsonExpansionTile> createState() => _JsonExpansionTileState();
}

class _JsonExpansionTileState extends State<_JsonExpansionTile> {
  final _ctrl = ExpansionTileController();

  bool _resolveExpanded() => _parseBool(widget.d['initiallyExpanded']);

  @override
  void didUpdateWidget(_JsonExpansionTile old) {
    super.didUpdateWidget(old);
    final expanded = _resolveExpanded();
    try {
      if (expanded && !_ctrl.isExpanded) _ctrl.expand();
      if (!expanded && _ctrl.isExpanded)  _ctrl.collapse();
    } catch (_) {}  // controller not yet attached on first frame
  }

  @override
  Widget build(BuildContext context) {
    final d        = widget.d;
    final dispatch = ActionDispatcher.of(context);
    final stateKey = d['stateKey'] as String?;

    final titleWidget = d['title'] is Map
        ? buildWidget(d['title'])
        : Text(d['title']?.toString() ?? '',
            style: parseTextStyle(d['titleStyle'] as Map<String, dynamic>?));

    final subtitleWidget = d['subtitle'] == null ? null
        : d['subtitle'] is Map
            ? buildWidget(d['subtitle'])
            : Text(d['subtitle'].toString(),
                style: parseTextStyle(d['subtitleStyle'] as Map<String, dynamic>?));

    final controlAffinity = switch (d['controlAffinity'] as String? ?? 'platform') {
      'leading'  => ListTileControlAffinity.leading,
      'trailing' => ListTileControlAffinity.trailing,
      _          => ListTileControlAffinity.platform,
    };

    final expandedCrossAxis = switch (d['expandedCrossAxisAlignment'] as String? ?? 'center') {
      'start'   => CrossAxisAlignment.start,
      'end'     => CrossAxisAlignment.end,
      'stretch' => CrossAxisAlignment.stretch,
      _         => CrossAxisAlignment.center,
    };

    return ExpansionTile(
      controller:                    _ctrl,
      title:                         titleWidget,
      subtitle:                      subtitleWidget,
      leading:                       _tileSlot(d['leading']),
      trailing:                      _tileSlot(d['trailing']),
      initiallyExpanded:             _resolveExpanded(),
      maintainState:                 d['maintainState']   as bool? ?? false,
      dense:                         d['dense']           as bool? ?? false,
      enableFeedback:                d['enableFeedback']  as bool? ?? true,
      showTrailingIcon:              d['showTrailingIcon'] as bool? ?? true,
      backgroundColor:               parseColor(d['backgroundColor']),
      collapsedBackgroundColor:      parseColor(d['collapsedBackgroundColor']),
      textColor:                     parseColor(d['textColor']),
      collapsedTextColor:            parseColor(d['collapsedTextColor']),
      iconColor:                     parseColor(d['iconColor']),
      collapsedIconColor:            parseColor(d['collapsedIconColor']),
      tilePadding:                   parseEdgeInsets(d['tilePadding']),
      childrenPadding:               parseEdgeInsets(d['childrenPadding']),
      expandedAlignment:             parseAlignment(d['expandedAlignment']),
      expandedCrossAxisAlignment:    expandedCrossAxis,
      clipBehavior:                  parseClip(d['clipBehavior']) ?? Clip.none,
      controlAffinity:               controlAffinity,
      shape:                         parseShape(d['shape']),
      collapsedShape:                parseShape(d['collapsedShape']),
      onExpansionChanged: (expanded) {
        if (stateKey != null) {
          dispatch?.call({'type': 'setState', 'set': {stateKey: expanded.toString()}});
        }
        final action = d['onExpansionChanged'] as Map<String, dynamic>?;
        if (action != null) dispatch?.call(action);
      },
      children: _buildChildren(d['children']),
    );
  }
}

// ── PageView ──────────────────────────────────────────────────────────────────

class _JsonPageView extends StatefulWidget {
  final Map<String, dynamic> d;
  const _JsonPageView(this.d);

  @override
  State<_JsonPageView> createState() => _JsonPageViewState();
}

class _JsonPageViewState extends State<_JsonPageView> {
  late PageController _ctrl;

  int _resolveInitialPage() {
    final raw = widget.d['initialPage'];
    if (raw == null) return 0;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw.toString()) ?? 0;
  }

  @override
  void initState() {
    super.initState();
    _ctrl = PageController(
      initialPage:      _resolveInitialPage(),
      viewportFraction: parseNum(widget.d['viewportFraction']) ?? 1.0,
      keepPage:         widget.d['keepPage'] as bool? ?? true,
    );
  }

  @override
  void didUpdateWidget(_JsonPageView old) {
    super.didUpdateWidget(old);
    // Jump to page when initialPage changes externally (e.g. from setState action)
    final incoming = _resolveInitialPage();
    if (_ctrl.hasClients && _ctrl.page?.round() != incoming) {
      final animate = widget.d['animatePageChange'] as bool? ?? true;
      if (animate) {
        _ctrl.animateToPage(
          incoming,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        _ctrl.jumpToPage(incoming);
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d         = widget.d;
    final dispatch  = ActionDispatcher.of(context);
    final stateKey  = d['stateKey'] as String?;
    final pages     = _buildChildren(d['children']);
    final scrollDir = d['scrollDirection'] == 'vertical'
        ? Axis.vertical
        : Axis.horizontal;

    final physics = switch (d['physics'] as String? ?? 'page') {
      'never'    => const NeverScrollableScrollPhysics(),
      'bouncing' => const BouncingScrollPhysics(),
      'clamping' => const ClampingScrollPhysics(),
      _          => const PageScrollPhysics(),
    };

    return PageView(
      controller:      _ctrl,
      scrollDirection: scrollDir,
      reverse:         d['reverse']      as bool? ?? false,
      pageSnapping:    d['pageSnapping']  as bool? ?? true,
      padEnds:         d['padEnds']       as bool? ?? true,
      physics:         physics,
      onPageChanged:   (i) {
        if (stateKey != null) {
          dispatch?.call({'type': 'setState', 'set': {stateKey: i.toString()}});
        }
        final action = d['onPageChanged'] as Map<String, dynamic>?;
        if (action != null) dispatch?.call(action);
      },
      children: pages,
    );
  }
}

// ── TabBar ────────────────────────────────────────────────────────────────────

class _JsonTabBar extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonTabBar(this.d);

  @override
  Widget build(BuildContext context) {
    final rawTabs    = (d['tabs'] as List<dynamic>?) ?? [];
    final initIndex  = (d['initialIndex'] as num?)?.toInt() ?? 0;

    final tabs = rawTabs.cast<Map<String, dynamic>>();

    final tabWidgets = tabs.map((t) {
      final iconData = t['icon'] != null ? parseIconData(t['icon'] as String) : null;
      final label    = t['label'] as String?;
      return Tab(
        text:    iconData == null ? label : null,
        icon:    iconData != null ? Icon(iconData) : null,
        child:   iconData != null && label != null
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(iconData),
                const SizedBox(height: 4),
                Text(label),
              ])
            : null,
        iconMargin: parseEdgeInsets(t['iconMargin']) ?? const EdgeInsets.only(bottom: 2),
        height:  parseNum(t['height']),
      );
    }).toList();

    final tabViews = tabs
        .map((t) => t['child'] != null ? buildWidget(t['child']) : const SizedBox.shrink())
        .toList();

    // TabBar style
    final isScrollable   = d['isScrollable']   as bool? ?? false;
    final labelColor     = parseColor(d['labelColor']);
    final unselLabelColor = parseColor(d['unselectedLabelColor']);
    final labelStyle     = parseTextStyle(d['labelStyle']      as Map<String, dynamic>?);
    final unselStyle     = parseTextStyle(d['unselectedLabelStyle'] as Map<String, dynamic>?);
    final indicatorColor = parseColor(d['indicatorColor']);
    final indicatorWeight = parseNum(d['indicatorWeight']) ?? 2.0;
    final indicatorPadding = parseEdgeInsets(d['indicatorPadding']) ?? EdgeInsets.zero;
    final dividerColor   = parseColor(d['dividerColor']);
    final bgColor        = parseColor(d['backgroundColor']);
    final tabPadding     = parseEdgeInsets(d['tabPadding']);
    final tabAlignment   = parseTabAlignment(d['tabAlignment']);
    final physics        = d['physics'] == 'never'
        ? const NeverScrollableScrollPhysics()
        : null;

    final tabBar = TabBar(
      tabs:                   tabWidgets,
      isScrollable:           isScrollable,
      labelColor:             labelColor,
      unselectedLabelColor:   unselLabelColor,
      labelStyle:             labelStyle,
      unselectedLabelStyle:   unselStyle,
      indicatorColor:         indicatorColor,
      indicatorWeight:        indicatorWeight,
      indicatorPadding:       indicatorPadding,
      dividerColor:           dividerColor,
      padding:                tabPadding,
      tabAlignment:           tabAlignment,
      physics:                physics,
    );

    final tabBarWithBg = bgColor != null
        ? ColoredBox(color: bgColor, child: tabBar)
        : tabBar;

    return DefaultTabController(
      length:       tabWidgets.length,
      initialIndex: initIndex.clamp(0, tabWidgets.length - 1),
      child: Column(
        children: [
          tabBarWithBg,
          Expanded(
            child: TabBarView(
              physics:  physics,
              children: tabViews,
            ),
          ),
        ],
      ),
    );
  }
}

// ── PopupMenu ─────────────────────────────────────────────────────────────────

class _JsonPopupMenu extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonPopupMenu(this.d);

  @override
  Widget build(BuildContext context) {
    final dispatch     = ActionDispatcher.of(context);
    final stateKey     = d['stateKey'] as String?;
    final rawItems     = (d['items'] as List<dynamic>?) ?? [];
    final initialValue = d['value']?.toString();
    final iconName     = d['icon'] as String?;
    final child        = d['child'] != null ? buildWidget(d['child']) : null;

    final items = <PopupMenuEntry<String>>[];
    for (final e in rawItems) {
      final item = e as Map<String, dynamic>;
      if (item['type'] == 'divider') {
        items.add(PopupMenuDivider(height: parseNum(item['height']) ?? 16.0));
        continue;
      }
      final val      = item['value']?.toString() ?? '';
      final label    = item['label']?.toString() ?? val;
      final iconData = item['icon'] != null ? parseIconData(item['icon'] as String) : null;
      final enabled  = item['enabled'] as bool? ?? true;
      items.add(PopupMenuItem<String>(
        value:   val,
        enabled: enabled,
        height:  parseNum(item['height']) ?? kMinInteractiveDimension,
        padding: parseEdgeInsets(item['padding']) as EdgeInsets?,
        child: iconData != null
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(iconData, size: 18),
                const SizedBox(width: 12),
                Text(label, style: parseTextStyle(item['labelStyle'] as Map<String, dynamic>?)),
              ])
            : Text(label, style: parseTextStyle(item['labelStyle'] as Map<String, dynamic>?)),
      ));
    }

    final radius = parseNum(d['borderRadius']);
    final offsetData = d['offset'] as Map<String, dynamic>?;

    return PopupMenuButton<String>(
      itemBuilder:   (_) => items,
      initialValue:  initialValue,
      onSelected:    (v) {
        if (stateKey != null) dispatch?.call({'type': 'setState', 'set': {stateKey: v}});
        final action = d['onSelected'] as Map<String, dynamic>?;
        if (action != null) dispatch?.call(action);
      },
      onCanceled:    () {
        final action = d['onCanceled'] as Map<String, dynamic>?;
        if (action != null) dispatch?.call(action);
      },
      tooltip:       d['tooltip'] as String?,
      elevation:     parseNum(d['elevation']),
      color:         parseColor(d['color']),
      shadowColor:   parseColor(d['shadowColor']),
      surfaceTintColor: parseColor(d['surfaceTintColor']),
      enabled:       d['enabled'] as bool? ?? true,
      padding:       parseEdgeInsets(d['padding']) ?? const EdgeInsets.all(8),
      offset:        offsetData != null
          ? Offset(parseNum(offsetData['x']) ?? 0, parseNum(offsetData['y']) ?? 0)
          : Offset.zero,
      shape:         radius != null
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))
          : parseShape(d['shape']),
      position:      d['position'] == 'under'
          ? PopupMenuPosition.under
          : PopupMenuPosition.over,
      clipBehavior:  parseClip(d['clipBehavior']) ?? Clip.none,
      icon:          child == null
          ? Icon(iconName != null ? parseIconData(iconName) : Icons.more_vert)
          : null,
      child:         child,
    );
  }
}

// ── InkWell ───────────────────────────────────────────────────────────────────

class _JsonInkWell extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonInkWell(this.d);

  @override
  Widget build(BuildContext context) {
    final dispatch = ActionDispatcher.of(context);
    final child    = d['child'] != null ? buildWidget(d['child']) : null;

    VoidCallback? _act(String key) {
      final action = d[key] as Map<String, dynamic>?;
      if (action == null || dispatch == null) return null;
      return () => dispatch(action);
    }

    final radius     = parseNum(d['borderRadius']);

    return InkWell(
      onTap:           _act('onTap'),
      onDoubleTap:     _act('onDoubleTap'),
      onLongPress:     _act('onLongPress'),
      onSecondaryTap:  _act('onSecondaryTap'),
      splashColor:     parseColor(d['splashColor']),
      highlightColor:  parseColor(d['highlightColor']),
      hoverColor:      parseColor(d['hoverColor']),
      focusColor:      parseColor(d['focusColor']),
      borderRadius:    radius != null ? BorderRadius.circular(radius) : null,
      customBorder:    radius == null ? parseShape(d['shape']) : null,
      enableFeedback:  d['enableFeedback'] as bool? ?? true,
      child:           child,
    );
  }
}

// ── GestureDetector ───────────────────────────────────────────────────────────

class _JsonGestureDetector extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonGestureDetector(this.d);

  @override
  Widget build(BuildContext context) {
    final dispatch = ActionDispatcher.of(context);
    final child    = d['child'] != null ? buildWidget(d['child']) : null;

    VoidCallback? _act(String key) {
      final action = d[key] as Map<String, dynamic>?;
      if (action == null || dispatch == null) return null;
      return () => dispatch(action);
    }

    return GestureDetector(
      onTap:              _act('onTap'),
      onDoubleTap:        _act('onDoubleTap'),
      onLongPress:        _act('onLongPress'),
      onSecondaryTap:     _act('onSecondaryTap'),
      onTertiaryTapUp:    d['onMiddleClick'] != null
          ? (_) => dispatch?.call(d['onMiddleClick'] as Map<String, dynamic>)
          : null,
      behavior:           _parseHitTestBehavior(d['behavior']),
      child:              child,
    );
  }
}

HitTestBehavior? _parseHitTestBehavior(dynamic v) {
  const map = {
    'deferToChild':     HitTestBehavior.deferToChild,
    'opaque':           HitTestBehavior.opaque,
    'translucent':      HitTestBehavior.translucent,
  };
  return map[v?.toString()];
}

// ── AspectRatio / FittedBox ───────────────────────────────────────────────────

Widget _buildAspectRatio(Map<String, dynamic> d) {
  final child = d['child'] != null ? buildWidget(d['child']) : const SizedBox.shrink();
  // ratio can be provided as a double or as "16/9" shorthand string
  final ratio = _parseRatio(d['ratio']) ?? 1.0;
  return AspectRatio(aspectRatio: ratio, child: child);
}

Widget _buildFittedBox(Map<String, dynamic> d) {
  final child = d['child'] != null ? buildWidget(d['child']) : const SizedBox.shrink();
  return FittedBox(
    fit:       _parseBoxFit(d['fit']) ?? BoxFit.contain,
    alignment: parseAlignment(d['alignment']) ?? Alignment.center,
    clipBehavior: parseClip(d['clipBehavior']) ?? Clip.none,
    child:     child,
  );
}

double? _parseRatio(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  final s = v.toString();
  // Support "16/9", "4/3", "1/1" shorthand
  final parts = s.split('/');
  if (parts.length == 2) {
    final a = double.tryParse(parts[0].trim());
    final b = double.tryParse(parts[1].trim());
    if (a != null && b != null && b != 0) return a / b;
  }
  return double.tryParse(s);
}

// ── Tooltip ───────────────────────────────────────────────────────────────────

Widget _buildTooltip(Map<String, dynamic> d) {
  final child = d['child'] != null ? buildWidget(d['child']) : const SizedBox.shrink();
  return Tooltip(
    message:          d['message']?.toString() ?? '',
    richMessage:      null,
    preferBelow:      d['preferBelow']  as bool?,
    verticalOffset:   parseNum(d['verticalOffset']),
    waitDuration:     d['waitDuration'] != null
        ? Duration(milliseconds: (d['waitDuration'] as num).toInt())
        : null,
    showDuration:     d['showDuration'] != null
        ? Duration(milliseconds: (d['showDuration'] as num).toInt())
        : null,
    textStyle:        parseTextStyle(d['textStyle'] as Map<String, dynamic>?),
    textAlign:        _parseTextAlign(d['textAlign']),
    decoration:       parseColor(d['backgroundColor']) != null || parseNum(d['borderRadius']) != null
        ? BoxDecoration(
            color:        parseColor(d['backgroundColor']),
            borderRadius: parseNum(d['borderRadius']) != null
                ? BorderRadius.circular(parseNum(d['borderRadius'])!)
                : null,
          )
        : null,
    padding:          parseEdgeInsets(d['padding']),
    margin:           parseEdgeInsets(d['margin']),
    child:            child,
  );
}

// ── ListTile ──────────────────────────────────────────────────────────────────

class _JsonListTile extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonListTile(this.d);

  @override
  Widget build(BuildContext context) {
    final dispatch = ActionDispatcher.of(context);

    VoidCallback? _tap(String key) {
      final action = d[key] as Map<String, dynamic>?;
      if (action == null) return null;
      return () => dispatch?.call(action);
    }

    return ListTile(
      title:            _tileText(d['title'], d['titleStyle']),
      subtitle:         _tileText(d['subtitle'], d['subtitleStyle']),
      leading:          _tileSlot(d['leading']),
      trailing:         _tileSlot(d['trailing']),
      onTap:            _tap('onTap'),
      onLongPress:      _tap('onLongPress'),
      enabled:          d['enabled']      as bool? ?? true,
      selected:         _parseBool(d['selected']),
      dense:            d['dense']        as bool? ?? false,
      isThreeLine:      d['isThreeLine']  as bool? ?? false,
      contentPadding:   parseEdgeInsets(d['contentPadding']),
      tileColor:        parseColor(d['tileColor']),
      selectedTileColor: parseColor(d['selectedTileColor']),
      selectedColor:    parseColor(d['selectedColor']),
      iconColor:        parseColor(d['iconColor']),
      textColor:        parseColor(d['textColor']),
      titleTextStyle:   parseTextStyle(d['titleStyle']    as Map<String, dynamic>?),
      subtitleTextStyle: parseTextStyle(d['subtitleStyle'] as Map<String, dynamic>?),
      horizontalTitleGap: parseNum(d['horizontalTitleGap']),
      minVerticalPadding: parseNum(d['minVerticalPadding']),
      minLeadingWidth:    parseNum(d['minLeadingWidth']),
      shape:            parseShape(d['shape']),
    );
  }
}

/// Accepts either a plain string (icon name) or a full widget object.
Widget? _tileSlot(dynamic v) {
  if (v == null) return null;
  if (v is String) {
    final icon = parseIconData(v);
    return icon != null ? Icon(icon) : null;
  }
  return buildWidget(v as Map<String, dynamic>);
}

Widget? _tileText(dynamic v, dynamic styleJson) {
  if (v == null) return null;
  if (v is Map<String, dynamic>) return buildWidget(v);
  return Text(v.toString(), style: parseTextStyle(styleJson as Map<String, dynamic>?));
}

// ── Dropdown ──────────────────────────────────────────────────────────────────

class _JsonDropdown extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonDropdown(this.d);

  @override
  Widget build(BuildContext context) {
    final rawItems  = (d['items'] as List<dynamic>?) ?? [];
    final value     = d['value']?.toString();
    final stateKey  = d['stateKey'] as String?;
    final dispatch  = ActionDispatcher.of(context);
    final enabled   = d['enabled'] as bool? ?? true;

    // Ensure value is actually in the items list; null otherwise
    final itemValues = rawItems
        .map((e) => (e as Map<String, dynamic>)['value']?.toString())
        .toSet();
    final safeValue = itemValues.contains(value) ? value : null;

    void onChanged(String? v) {
      if (v == null) return;
      if (stateKey != null) dispatch?.call({'type': 'setState', 'set': {stateKey: v}});
      final action = d['onChanged'] as Map<String, dynamic>?;
      if (action != null) dispatch?.call(action);
    }

    final items = rawItems.map((e) {
      final item     = e as Map<String, dynamic>;
      final itemVal  = item['value']?.toString() ?? '';
      final itemLabel = item['label']?.toString() ?? itemVal;
      final iconData  = item['icon'] != null ? parseIconData(item['icon'] as String) : null;
      return DropdownMenuItem<String>(
        value: itemVal,
        child: iconData != null
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(iconData, size: 18),
                const SizedBox(width: 8),
                Text(itemLabel),
              ])
            : Text(itemLabel),
      );
    }).toList();

    final borderRadius = parseNum(d['borderRadius']);

    Widget dropdown = DropdownButton<String>(
      value:            safeValue,
      items:            items,
      onChanged:        enabled ? onChanged : null,
      hint:             d['hint'] != null ? Text(d['hint'].toString()) : null,
      disabledHint:     d['disabledHint'] != null ? Text(d['disabledHint'].toString()) : null,
      style:            parseTextStyle(d['style'] as Map<String, dynamic>?),
      dropdownColor:    parseColor(d['dropdownColor']),
      iconEnabledColor: parseColor(d['iconColor']),
      iconDisabledColor: parseColor(d['iconDisabledColor']),
      iconSize:         parseNum(d['iconSize']) ?? 24.0,
      elevation:        (d['elevation'] as num?)?.toInt() ?? 8,
      isDense:          d['isDense']    as bool? ?? false,
      isExpanded:       d['isExpanded'] as bool? ?? false,
      menuMaxHeight:    parseNum(d['menuMaxHeight']),
      borderRadius:     borderRadius != null ? BorderRadius.circular(borderRadius) : null,
      underline:        d['underline'] == false ? const SizedBox.shrink() : null,
      padding:          parseEdgeInsets(d['padding']),
    );

    // Optional decoration wrapper (border / fill)
    final decorData = d['decoration'] as Map<String, dynamic>?;
    if (decorData != null) {
      dropdown = InputDecorator(
        decoration: _parseInputDecoration(decorData),
        child: dropdown,
      );
    }

    return dropdown;
  }
}

// ── Radio ─────────────────────────────────────────────────────────────────────

class _JsonRadio extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonRadio(this.d);

  @override
  Widget build(BuildContext context) {
    final value      = d['value']?.toString() ?? '';
    final groupValue = d['groupValue']?.toString();
    final stateKey   = d['stateKey'] as String?;
    final dispatch   = ActionDispatcher.of(context);

    void onChanged(String? v) {
      if (stateKey != null && v != null) {
        dispatch?.call({'type': 'setState', 'set': {stateKey: v}});
      }
      final action = d['onChanged'] as Map<String, dynamic>?;
      if (action != null) dispatch?.call(action);
    }

    final radio = Radio<String>(
      value:          value,
      groupValue:     groupValue,
      onChanged:      d['enabled'] == false ? null : onChanged,
      activeColor:    parseColor(d['activeColor']),
      fillColor:      parseColor(d['fillColor']) != null
          ? WidgetStateProperty.all(parseColor(d['fillColor']))
          : null,
      focusColor:     parseColor(d['focusColor']),
      hoverColor:     parseColor(d['hoverColor']),
      toggleable:     d['toggleable'] as bool? ?? false,
    );

    final label = d['label'] as String?;
    if (label == null) return radio;

    return InkWell(
      onTap: d['enabled'] == false ? null : () => onChanged(value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          radio,
          const SizedBox(width: 4),
          Text(label, style: parseTextStyle(d['labelStyle'] as Map<String, dynamic>?)),
        ],
      ),
    );
  }
}

// ── Checkbox ──────────────────────────────────────────────────────────────────

class _JsonCheckbox extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonCheckbox(this.d);

  @override
  Widget build(BuildContext context) {
    // "tristate: true" + value null → indeterminate (−)
    final tristate = d['tristate'] as bool? ?? false;
    final rawValue = d['value'];
    final bool? value = rawValue == null || rawValue.toString() == 'null'
        ? null
        : _parseBool(rawValue);

    final stateKey = d['stateKey'] as String?;
    final dispatch = ActionDispatcher.of(context);

    void onChanged(bool? v) {
      if (stateKey != null) {
        dispatch?.call({'type': 'setState', 'set': {stateKey: v?.toString() ?? 'null'}});
      }
      final action = d['onChanged'] as Map<String, dynamic>?;
      if (action != null) dispatch?.call(action);
    }

    final checkbox = Checkbox(
      value:            tristate ? value : (value ?? false),
      tristate:         tristate,
      onChanged:        d['enabled'] == false ? null : onChanged,
      activeColor:      parseColor(d['activeColor']),
      checkColor:       parseColor(d['checkColor']),
      fillColor:        parseColor(d['fillColor']) != null
          ? WidgetStateProperty.all(parseColor(d['fillColor']))
          : null,
      focusColor:       parseColor(d['focusColor']),
      hoverColor:       parseColor(d['hoverColor']),
      side:             parseColor(d['borderColor']) != null
          ? BorderSide(
              color: parseColor(d['borderColor'])!,
              width: parseNum(d['borderWidth']) ?? 2.0,
            )
          : null,
      shape:            parseNum(d['borderRadius']) != null
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(parseNum(d['borderRadius'])!),
            )
          : null,
      isError:          d['isError'] as bool? ?? false,
    );

    // Optionally wrap in a labeled row
    final label = d['label'] as String?;
    if (label == null) return checkbox;

    return InkWell(
      onTap: d['enabled'] == false ? null : () => onChanged(!(value ?? false)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          checkbox,
          const SizedBox(width: 4),
          Text(label, style: parseTextStyle(d['labelStyle'] as Map<String, dynamic>?)),
        ],
      ),
    );
  }
}

// ── Slider ────────────────────────────────────────────────────────────────────

class _JsonSlider extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonSlider(this.d);

  @override
  Widget build(BuildContext context) {
    final min   = parseNum(d['min'])   ?? 0.0;
    final max   = parseNum(d['max'])   ?? 1.0;
    final raw   = d['value'];
    final value = (raw != null
            ? (raw is num ? raw.toDouble() : double.tryParse(raw.toString()))
            : null)
        ?.clamp(min, max) ?? min;

    final stateKey  = d['stateKey'] as String?;
    final dispatch  = ActionDispatcher.of(context);

    void emit(String key, double v) {
      final action = d[key] as Map<String, dynamic>?;
      if (action != null) dispatch?.call(action);
    }

    return Slider(
      value:         value,
      min:           min,
      max:           max,
      divisions:     (d['divisions'] as num?)?.toInt(),
      label:         d['label']?.toString(),
      activeColor:   parseColor(d['activeColor']),
      inactiveColor: parseColor(d['inactiveColor']),
      thumbColor:    parseColor(d['thumbColor']),
      onChanged: d['enabled'] == false ? null : (v) {
        if (stateKey != null) {
          dispatch?.call({'type': 'setState', 'set': {stateKey: v.toString()}});
        }
        emit('onChanged', v);
      },
      onChangeEnd: (v) => emit('onChangeEnd', v),
    );
  }
}

// ── Switch ────────────────────────────────────────────────────────────────────

class _JsonSwitch extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonSwitch(this.d);

  @override
  Widget build(BuildContext context) {
    final value    = _parseBool(d['value']);
    final stateKey = d['stateKey'] as String?;
    final dispatch = ActionDispatcher.of(context);

    void onChanged(bool v) {
      if (stateKey != null) {
        dispatch?.call({'type': 'setState', 'set': {stateKey: v.toString()}});
      }
      final action = d['onChanged'] as Map<String, dynamic>?;
      if (action != null) dispatch?.call(action);
    }

    final trackOutlineColor = parseColor(d['trackOutlineColor']);

    return Switch(
      value:              value,
      onChanged:          d['enabled'] == false ? null : onChanged,
      activeColor:        parseColor(d['activeColor']),
      activeTrackColor:   parseColor(d['activeTrackColor']),
      inactiveThumbColor: parseColor(d['inactiveThumbColor']),
      inactiveTrackColor: parseColor(d['inactiveTrackColor']),
      trackOutlineColor:  trackOutlineColor != null
          ? WidgetStateProperty.all(trackOutlineColor)
          : null,
    );
  }
}

// ── TextField ─────────────────────────────────────────────────────────────────

class _JsonTextField extends StatefulWidget {
  final Map<String, dynamic> d;
  const _JsonTextField(this.d);

  @override
  State<_JsonTextField> createState() => _JsonTextFieldState();
}

class _JsonTextFieldState extends State<_JsonTextField> {
  late final TextEditingController _ctrl;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _ctrl  = TextEditingController(text: widget.d['value']?.toString() ?? '');
    _focus = FocusNode();
  }

  @override
  void didUpdateWidget(_JsonTextField old) {
    super.didUpdateWidget(old);
    // Sync external state changes only when the field is not focused
    // to avoid clobbering the user's in-progress typing.
    final incoming = widget.d['value']?.toString() ?? '';
    if (!_focus.hasFocus && _ctrl.text != incoming) {
      _ctrl.text = incoming;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d        = widget.d;
    final stateKey = d['stateKey'] as String?;
    final dispatch = ActionDispatcher.of(context);

    void onChanged(String v) {
      if (stateKey != null) dispatch?.call({'type': 'setState', 'set': {stateKey: v}});
      final action = d['onChanged'] as Map<String, dynamic>?;
      if (action != null) dispatch?.call(action);
    }

    void onSubmitted(String v) {
      final action = d['onSubmitted'] as Map<String, dynamic>?;
      if (action != null) dispatch?.call(action);
    }

    return TextField(
      controller:     _ctrl,
      focusNode:      _focus,
      onChanged:      onChanged,
      onSubmitted:    onSubmitted,
      obscureText:    d['obscureText']  as bool? ?? false,
      readOnly:       d['readOnly']     as bool? ?? false,
      enabled:        d['enabled']      as bool? ?? true,
      autofocus:      d['autofocus']    as bool? ?? false,
      maxLines:       d['obscureText'] == true ? 1 : (d['maxLines'] as num?)?.toInt() ?? 1,
      minLines:       (d['minLines']   as num?)?.toInt(),
      maxLength:      (d['maxLength']  as num?)?.toInt(),
      textAlign:      _parseTextAlign(d['textAlign']) ?? TextAlign.start,
      keyboardType:   _parseKeyboardType(d['keyboardType']),
      style:          parseTextStyle(d['style'] as Map<String, dynamic>?),
      decoration:     _parseInputDecoration(d),
    );
  }
}

InputDecoration _parseInputDecoration(Map<String, dynamic> d) {
  final dec         = d['decoration'] as Map<String, dynamic>? ?? d;
  final borderType  = dec['border']   as String? ?? 'underline';
  final radius      = parseNum(dec['borderRadius']) ?? 4.0;
  final filled      = dec['filled']   as bool? ?? dec['fillColor'] != null;
  final fillColor   = parseColor(dec['fillColor']);

  InputBorder _border(String type, Color? color) {
    final side = BorderSide(color: color ?? Colors.grey, width: parseNum(dec['borderWidth']) ?? 1.0);
    return switch (type) {
      'outline' => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide:   color != null ? side : const BorderSide(),
        ),
      'none'    => InputBorder.none,
      _         => UnderlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide:   color != null ? side : const BorderSide(),
        ),
    };
  }

  Widget? prefixIcon = dec['prefixIcon'] != null
      ? Icon(parseIconData(dec['prefixIcon'] as String))
      : null;
  Widget? suffixIcon = dec['suffixIcon'] != null
      ? Icon(parseIconData(dec['suffixIcon'] as String))
      : null;

  return InputDecoration(
    hintText:          dec['hint']        as String?,
    labelText:         dec['label']       as String?,
    helperText:        dec['helperText']  as String?,
    errorText:         dec['errorText']   as String?,
    counterText:       dec['counterText'] as String?,
    prefixText:        dec['prefixText']  as String?,
    suffixText:        dec['suffixText']  as String?,
    hintStyle:         parseTextStyle(dec['hintStyle']  as Map<String, dynamic>?),
    labelStyle:        parseTextStyle(dec['labelStyle'] as Map<String, dynamic>?),
    helperStyle:       parseTextStyle(dec['helperStyle'] as Map<String, dynamic>?),
    errorStyle:        parseTextStyle(dec['errorStyle'] as Map<String, dynamic>?),
    prefixIcon:        prefixIcon,
    suffixIcon:        suffixIcon,
    filled:            filled,
    fillColor:         fillColor,
    contentPadding:    parseEdgeInsets(dec['contentPadding']),
    border:            _border(borderType, null),
    enabledBorder:     _border(borderType, parseColor(dec['borderColor'])),
    focusedBorder:     _border(borderType, parseColor(dec['focusedBorderColor'])),
    errorBorder:       _border(borderType, parseColor(dec['errorBorderColor'])),
    disabledBorder:    _border(borderType, parseColor(dec['disabledBorderColor'])),
    isDense:           dec['dense'] as bool?,
  );
}

TextInputType? _parseKeyboardType(dynamic v) {
  const map = {
    'text':      TextInputType.text,
    'number':    TextInputType.number,
    'email':     TextInputType.emailAddress,
    'phone':     TextInputType.phone,
    'multiline': TextInputType.multiline,
    'url':       TextInputType.url,
    'datetime':  TextInputType.datetime,
  };
  return map[v?.toString()];
}

// ── Badge ─────────────────────────────────────────────────────────────────────

Widget _buildBadge(Map<String, dynamic> d) {
  final child     = d['child'] != null ? buildWidget(d['child']) : null;
  // label takes priority; count is a convenience alias formatted as a string
  final labelText = d['label']?.toString() ?? d['count']?.toString();
  final visible   = _parseBool(d['isLabelVisible'] ?? true);

  final offsetData = d['offset'] as Map<String, dynamic>?;
  final offset = offsetData != null
      ? Offset(parseNum(offsetData['x']) ?? 0, parseNum(offsetData['y']) ?? 0)
      : null;

  return Badge(
    label:           labelText != null ? Text(labelText, style: parseTextStyle(d['textStyle'] as Map<String,dynamic>?)) : null,
    backgroundColor: parseColor(d['backgroundColor']),
    textColor:       parseColor(d['textColor']),
    textStyle:       parseTextStyle(d['textStyle'] as Map<String, dynamic>?),
    alignment:       parseAlignment(d['alignment']) ?? AlignmentDirectional.topEnd,
    offset:          offset,
    isLabelVisible:  visible,
    child:           child,
  );
}

// ── Progress Indicator ────────────────────────────────────────────────────────

Widget _buildProgressIndicator(Map<String, dynamic> d) {
  final variant = d['variant'] as String? ?? 'circular';
  // value: null → indeterminate; numeric string or double → determinate (0.0–1.0)
  final raw   = d['value'];
  final value = raw != null ? (raw is num ? raw.toDouble() : double.tryParse(raw.toString())) : null;
  final color             = parseColor(d['color']);
  final backgroundColor   = parseColor(d['backgroundColor']);
  final strokeWidth       = parseNum(d['strokeWidth']);
  final strokeAlign       = parseNum(d['strokeAlign']);
  final semanticsLabel    = d['semanticsLabel'] as String?;
  final semanticsValue    = d['semanticsValue'] as String?;

  if (variant == 'linear') {
    Widget indicator = LinearProgressIndicator(
      value:            value,
      color:            color,
      backgroundColor:  backgroundColor,
      minHeight:        parseNum(d['minHeight']),
      semanticsLabel:   semanticsLabel,
      semanticsValue:   semanticsValue,
      borderRadius:     parseNum(d['borderRadius']) != null
          ? BorderRadius.circular(parseNum(d['borderRadius'])!)
          : BorderRadius.zero,
    );

    final width = parseNum(d['width']);
    if (width != null) indicator = SizedBox(width: width, child: indicator);
    return indicator;
  }

  // circular (default)
  return SizedBox(
    width:  parseNum(d['size']),
    height: parseNum(d['size']),
    child: CircularProgressIndicator(
      value:           value,
      color:           color,
      backgroundColor: backgroundColor,
      strokeWidth:     strokeWidth ?? 4.0,
      strokeAlign:     strokeAlign ?? CircularProgressIndicator.strokeAlignCenter,
      semanticsLabel:  semanticsLabel,
      semanticsValue:  semanticsValue,
    ),
  );
}

// ── Chip ─────────────────────────────────────────────────────────────────────

class _JsonChip extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonChip(this.d);

  @override
  Widget build(BuildContext context) {
    final variant    = d['variant'] as String? ?? 'assist';
    final label      = d['label']  as String? ?? '';
    final iconName   = d['icon']   as String?;
    final disabled   = d['disabled'] as bool? ?? false;
    final selected   = _parseBool(d['selected']);
    final action     = d['action']       as Map<String, dynamic>?;
    final deleteAction = d['deleteAction'] as Map<String, dynamic>?;

    final dispatch   = ActionDispatcher.of(context);
    final onPressed  = (disabled || action == null || dispatch == null)
        ? null
        : () => dispatch(action);
    final onDeleted  = (deleteAction == null || dispatch == null)
        ? null
        : () => dispatch(deleteAction);

    final labelWidget = Text(label, style: parseTextStyle(d['labelStyle'] as Map<String,dynamic>?));
    final avatar      = iconName != null ? Icon(parseIconData(iconName)) : null;
    final chipShape   = _parseChipShape(d);
    final chipSide    = _parseChipSide(d);

    final backgroundColor = parseColor(d['backgroundColor']);
    final selectedColor   = parseColor(d['selectedColor']);
    final labelPadding    = parseEdgeInsets(d['labelPadding']);
    final padding         = parseEdgeInsets(d['padding']);
    final elevation       = parseNum(d['elevation']);

    switch (variant) {
      case 'filter':
        return FilterChip(
          label:           labelWidget,
          avatar:          avatar,
          selected:        selected,
          onSelected:      disabled ? null : (v) { if (action != null) dispatch?.call(action); },
          backgroundColor: backgroundColor,
          selectedColor:   selectedColor,
          labelPadding:    labelPadding,
          padding:         padding,
          elevation:       elevation,
          shape:           chipShape,
          side:            chipSide,
          showCheckmark:   d['showCheckmark'] as bool?,
        );

      case 'input':
        return InputChip(
          label:           labelWidget,
          avatar:          avatar,
          selected:        selected,
          onPressed:       onPressed,
          onDeleted:       onDeleted,
          deleteIcon:      d['deleteIcon'] != null ? Icon(parseIconData(d['deleteIcon'])) : null,
          isEnabled:       !disabled,
          backgroundColor: backgroundColor,
          selectedColor:   selectedColor,
          labelPadding:    labelPadding,
          padding:         padding,
          elevation:       elevation,
          shape:           chipShape,
          side:            chipSide,
        );

      case 'suggestion':
        return ActionChip(
          label:           labelWidget,
          onPressed:       onPressed,
          backgroundColor: backgroundColor,
          labelPadding:    labelPadding,
          padding:         padding,
          elevation:       elevation,
          shape:           chipShape,
          side:            chipSide,
        );

      default: // assist
        return ActionChip(
          label:           labelWidget,
          avatar:          avatar,
          onPressed:       onPressed,
          backgroundColor: backgroundColor,
          labelPadding:    labelPadding,
          padding:         padding,
          elevation:       elevation,
          shape:           chipShape,
          side:            chipSide,
          tooltip:         d['tooltip'] as String?,
        );
    }
  }
}

bool _parseBool(dynamic v) {
  if (v is bool) return v;
  return v?.toString() == 'true';
}

OutlinedBorder? _parseChipShape(Map<String, dynamic> d) {
  final radius      = parseNum(d['borderRadius']);
  final borderColor = parseColor(d['borderColor']);
  if (radius == null && borderColor == null) return null;
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius ?? 8),
    side: borderColor != null
        ? BorderSide(color: borderColor, width: parseNum(d['borderWidth']) ?? 1.0)
        : BorderSide.none,
  );
}

BorderSide? _parseChipSide(Map<String, dynamic> d) {
  final color = parseColor(d['borderColor']);
  if (color == null) return null;
  return BorderSide(color: color, width: parseNum(d['borderWidth']) ?? 1.0);
}

// ── Wrap ─────────────────────────────────────────────────────────────────────

Widget _buildWrap(Map<String, dynamic> d) {
  final direction = d['direction'] == 'vertical' ? Axis.vertical : Axis.horizontal;
  return Wrap(
    direction:         direction,
    alignment:         _parseWrapAlignment(d['alignment']),
    runAlignment:      _parseWrapAlignment(d['runAlignment']),
    crossAxisAlignment: _parseWrapCrossAlignment(d['crossAxisAlignment']),
    spacing:           parseNum(d['spacing'])    ?? 0.0,
    runSpacing:        parseNum(d['runSpacing']) ?? 0.0,
    children:          _buildChildren(d['children']),
  );
}

WrapAlignment _parseWrapAlignment(dynamic v) {
  const map = {
    'start':        WrapAlignment.start,
    'end':          WrapAlignment.end,
    'center':       WrapAlignment.center,
    'spaceBetween': WrapAlignment.spaceBetween,
    'spaceAround':  WrapAlignment.spaceAround,
    'spaceEvenly':  WrapAlignment.spaceEvenly,
  };
  return map[v?.toString()] ?? WrapAlignment.start;
}

WrapCrossAlignment _parseWrapCrossAlignment(dynamic v) {
  const map = {
    'start':  WrapCrossAlignment.start,
    'end':    WrapCrossAlignment.end,
    'center': WrapCrossAlignment.center,
  };
  return map[v?.toString()] ?? WrapCrossAlignment.start;
}

// ── Stack ────────────────────────────────────────────────────────────────────

Widget _buildStack(Map<String, dynamic> d) {
  final alignment = parseAlignment(d['alignment']) ?? Alignment.topLeft;
  final fit       = d['fit'] == 'expand'   ? StackFit.expand
                  : d['fit'] == 'passthrough' ? StackFit.passthrough
                  : StackFit.loose;
  final clip      = parseClip(d['clipBehavior']) ?? Clip.hardEdge;
  final children  = _buildChildren(d['children']);
  return Stack(alignment: alignment, fit: fit, clipBehavior: clip, children: children);
}

Widget _buildPositioned(Map<String, dynamic> d) {
  final child = d['child'] != null ? buildWidget(d['child']) : const SizedBox.shrink();
  return Positioned(
    left:   parseNum(d['left']),
    top:    parseNum(d['top']),
    right:  parseNum(d['right']),
    bottom: parseNum(d['bottom']),
    width:  parseNum(d['width']),
    height: parseNum(d['height']),
    child:  child,
  );
}

// ── Divider ──────────────────────────────────────────────────────────────────

Widget _buildDivider(Map<String, dynamic> d, {required bool vertical}) {
  final color     = parseColor(d['color']);
  final thickness = parseNum(d['thickness']);
  final indent    = parseNum(d['indent']);
  final endIndent = parseNum(d['endIndent']);

  if (vertical) {
    return VerticalDivider(
      color:     color,
      thickness: thickness,
      width:     parseNum(d['width']),
      indent:    indent,
      endIndent: endIndent,
    );
  }
  return Divider(
    color:     color,
    thickness: thickness,
    height:    parseNum(d['height']),
    indent:    indent,
    endIndent: endIndent,
  );
}

// ── Card ─────────────────────────────────────────────────────────────────────

Widget _buildCard(Map<String, dynamic> d) {
  final variant          = d['variant'] as String? ?? 'elevated';
  final margin           = parseEdgeInsets(d['margin']);
  final padding          = parseEdgeInsets(d['padding']);
  final color            = parseColor(d['color']);
  final shadowColor      = parseColor(d['shadowColor']);
  final surfaceTintColor = parseColor(d['surfaceTintColor']);
  final elevation        = parseNum(d['elevation']);
  final clipBehavior     = parseClip(d['clipBehavior']) ?? Clip.none;

  Widget? child = d['child'] != null ? buildWidget(d['child']) : null;
  if (child != null && padding != null) {
    child = Padding(padding: padding, child: child);
  }

  ShapeBorder? shape;
  final radius      = parseNum(d['borderRadius']);
  final borderColor = parseColor(d['borderColor']);
  if (radius != null || borderColor != null) {
    shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius ?? 12),
      side: borderColor != null
          ? BorderSide(color: borderColor, width: parseNum(d['borderWidth']) ?? 1.0)
          : BorderSide.none,
    );
  }

  switch (variant) {
    case 'filled':
      return Card.filled(
        margin: margin, color: color, shadowColor: shadowColor,
        surfaceTintColor: surfaceTintColor, elevation: elevation,
        shape: shape, clipBehavior: clipBehavior, child: child,
      );
    case 'outlined':
      return Card.outlined(
        margin: margin, color: color, shadowColor: shadowColor,
        surfaceTintColor: surfaceTintColor, elevation: elevation,
        shape: shape, clipBehavior: clipBehavior, child: child,
      );
    default: // elevated
      return Card(
        margin: margin, color: color, shadowColor: shadowColor,
        surfaceTintColor: surfaceTintColor, elevation: elevation,
        shape: shape, clipBehavior: clipBehavior, child: child,
      );
  }
}

// ── Button ───────────────────────────────────────────────────────────────────

class _JsonButton extends StatelessWidget {
  final Map<String, dynamic> d;
  const _JsonButton(this.d);

  @override
  Widget build(BuildContext context) {
    final variant  = d['variant'] as String? ?? 'elevated';
    final label    = d['label']   as String? ?? '';
    final iconName = d['icon']    as String?;
    final disabled = d['disabled'] as bool? ?? false;
    final actionJson = d['action'] as Map<String, dynamic>?;
    final style    = _parseButtonStyle(d['style'] as Map<String, dynamic>?);

    final dispatch = ActionDispatcher.of(context);
    final onPressed = (disabled || actionJson == null || dispatch == null)
        ? null
        : () => dispatch(actionJson);

    final iconData = iconName != null ? parseIconData(iconName) : null;

    switch (variant) {
      case 'text':
        if (iconData != null) {
          return TextButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(iconData),
            label: Text(label),
          );
        }
        return TextButton(onPressed: onPressed, style: style, child: Text(label));

      case 'outlined':
        if (iconData != null) {
          return OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(iconData),
            label: Text(label),
          );
        }
        return OutlinedButton(onPressed: onPressed, style: style, child: Text(label));

      case 'filled':
        if (iconData != null) {
          return FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(iconData),
            label: Text(label),
          );
        }
        return FilledButton(onPressed: onPressed, style: style, child: Text(label));

      case 'icon':
        return IconButton(
          onPressed: onPressed,
          icon: Icon(iconData ?? Icons.radio_button_unchecked),
          color: _styleColor(d['style'], 'foregroundColor'),
          iconSize: parseNum((d['style'] as Map<String, dynamic>?)?['iconSize']),
          tooltip: d['tooltip'] as String?,
          style: style,
        );

      default: // elevated
        if (iconData != null) {
          return ElevatedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(iconData),
            label: Text(label),
          );
        }
        return ElevatedButton(onPressed: onPressed, style: style, child: Text(label));
    }
  }
}

ButtonStyle? _parseButtonStyle(Map<String, dynamic>? d) {
  if (d == null) return null;

  BorderRadius? borderRadius;
  final radius = parseNum(d['borderRadius']);
  if (radius != null) borderRadius = BorderRadius.circular(radius);

  BorderSide? side;
  if (d['borderColor'] != null) {
    side = BorderSide(
      color: parseColor(d['borderColor'])!,
      width: parseNum(d['borderWidth']) ?? 1.0,
    );
  }

  Size? fixedSize;
  if (d['fixedSize'] != null) {
    final fs = d['fixedSize'] as Map<String, dynamic>;
    fixedSize = Size(parseNum(fs['width']) ?? double.infinity, parseNum(fs['height']) ?? double.infinity);
  }

  return ButtonStyle(
    backgroundColor: parseColor(d['backgroundColor']) != null
        ? WidgetStateProperty.all(parseColor(d['backgroundColor']))
        : null,
    foregroundColor: parseColor(d['foregroundColor']) != null
        ? WidgetStateProperty.all(parseColor(d['foregroundColor']))
        : null,
    overlayColor: parseColor(d['overlayColor']) != null
        ? WidgetStateProperty.all(parseColor(d['overlayColor']))
        : null,
    elevation: parseNum(d['elevation']) != null
        ? WidgetStateProperty.all(parseNum(d['elevation']))
        : null,
    padding: parseEdgeInsets(d['padding']) != null
        ? WidgetStateProperty.all(parseEdgeInsets(d['padding']))
        : null,
    textStyle: parseTextStyle(d['textStyle']) != null
        ? WidgetStateProperty.all(parseTextStyle(d['textStyle']))
        : null,
    shape: (borderRadius != null || side != null)
        ? WidgetStateProperty.all(RoundedRectangleBorder(
            borderRadius: borderRadius ?? BorderRadius.zero,
            side: side ?? BorderSide.none,
          ))
        : null,
    fixedSize: fixedSize != null
        ? WidgetStateProperty.all(fixedSize)
        : null,
  );
}

Color? _styleColor(dynamic style, String key) {
  if (style is! Map<String, dynamic>) return null;
  return parseColor(style[key]);
}

// ── Helpers ──────────────────────────────────────────────────────────────────

List<Widget> _buildChildren(dynamic v) {
  if (v == null) return [];
  return (v as List<dynamic>).map(buildWidget).toList();
}

Widget _wrapScroll(Widget child, bool? scrollable) {
  if (scrollable != true) return child;
  return SingleChildScrollView(child: child);
}

MainAxisAlignment _parseMainAxis(dynamic v) {
  const map = {
    'start':        MainAxisAlignment.start,
    'end':          MainAxisAlignment.end,
    'center':       MainAxisAlignment.center,
    'spaceBetween': MainAxisAlignment.spaceBetween,
    'spaceAround':  MainAxisAlignment.spaceAround,
    'spaceEvenly':  MainAxisAlignment.spaceEvenly,
  };
  return map[v?.toString()] ?? MainAxisAlignment.start;
}

CrossAxisAlignment _parseCrossAxis(dynamic v) {
  const map = {
    'start':    CrossAxisAlignment.start,
    'end':      CrossAxisAlignment.end,
    'center':   CrossAxisAlignment.center,
    'stretch':  CrossAxisAlignment.stretch,
    'baseline': CrossAxisAlignment.baseline,
  };
  return map[v?.toString()] ?? CrossAxisAlignment.center;
}

MainAxisSize _parseMainAxisSize(dynamic v) =>
    v?.toString() == 'min' ? MainAxisSize.min : MainAxisSize.max;

TextAlign? _parseTextAlign(dynamic v) {
  const map = {
    'left':    TextAlign.left,
    'right':   TextAlign.right,
    'center':  TextAlign.center,
    'justify': TextAlign.justify,
    'start':   TextAlign.start,
    'end':     TextAlign.end,
  };
  return map[v?.toString()];
}

TextOverflow? _parseOverflow(dynamic v) {
  const map = {
    'ellipsis': TextOverflow.ellipsis,
    'clip':     TextOverflow.clip,
    'fade':     TextOverflow.fade,
    'visible':  TextOverflow.visible,
  };
  return map[v?.toString()];
}
