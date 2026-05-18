import 'dart:async';
import 'package:flutter/material.dart' hide ActionDispatcher;
import '../parser/helpers.dart';
import '../parser/template_resolver.dart';
import '../features/appbar/appbar_builder.dart';
import '../features/appbar/sliver_appbar_builder.dart';
import '../features/body/body_builder.dart';
import '../features/fab/fab_builder.dart';
import '../features/drawer/drawer_builder.dart';
import '../features/bottom_nav/bottom_nav_builder.dart';
import '../features/app_theme/app_theme_builder.dart';
import '../features/action/action_dispatcher.dart';
import '../features/navigation_rail/navigation_rail_builder.dart';
import '../../backend/services/socket_service.dart';
import '../../backend/services/http_service.dart';
import '../../backend/models/socket_event.dart';
import '../../backend/state/state_store.dart';
import '../../backend/state/binding_processor.dart';

/// Renders a full Flutter screen from a parsed JSON map.
///
/// Lifecycle:
///   1. [StateStore] initialised from `"state"` key.
///   2. [SocketService] started if `"sockets"` key present.
///   3. [HttpService] started if `"http"` key present.
///   4. Both event streams merged → [BindingProcessor] → [StateStore].
///   5. Body wrapped in [StreamBuilder] — rebuilds on every state change.
///   6. `{{varName}}` templates resolved against current state before each build.
class RenderedScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  const RenderedScreen({super.key, required this.data});

  @override
  State<RenderedScreen> createState() => _RenderedScreenState();
}

class _RenderedScreenState extends State<RenderedScreen> {
  late final StateStore _store;
  SocketService?           _sockets;
  HttpService?             _http;
  BindingProcessor?        _processor;
  ScaffoldMessengerState?  _messenger;
  BuildContext?            _context;
  // Merges socket + HTTP event streams into one for BindingProcessor
  final _eventBus = StreamController<SocketEvent>.broadcast();
  late int _bottomNavIndex;
  late int _railIndex;

  @override
  void initState() {
    super.initState();
    _store = StateStore(
      widget.data['state'] as Map<String, dynamic>? ?? {},
    );
    _bottomNavIndex = bottomNavInitialIndex(widget.data['bottomNavigationBar']);
    _railIndex      = navigationRailInitialIndex(widget.data['navigationRail']);
    _initBackend();
  }

  Future<void> _initBackend() async {
    final socketsJson = widget.data['sockets'] as List<dynamic>?;
    final httpJson    = widget.data['http']    as List<dynamic>?;

    if (socketsJson == null && httpJson == null) return;

    // Collect all entries that may carry "bind" configs for BindingProcessor
    final allJson = <dynamic>[
      ...?socketsJson,
      ...?httpJson,
    ];

    // Pipe each service's events into the shared bus
    if (socketsJson != null) {
      final service = SocketService.fromJson(socketsJson);
      service.events.listen(_eventBus.add);
      service.events.listen((e) => debugPrint('[socket] $e'));
      _sockets = service;
    }

    if (httpJson != null) {
      final service = HttpService.fromJson(httpJson);
      service.events.listen(_eventBus.add);
      service.events.listen((e) => debugPrint('[http] $e'));
      _http = service;
    }

    // Wire merged stream → StateStore before starting so no events are missed
    _processor = BindingProcessor(
      allJson: allJson,
      store:   _store,
      events:  _eventBus.stream,
    );

    await _sockets?.startAll();
    await _http?.startAll();

    if (mounted) setState(() {});
  }

  void _dispatch(Map<String, dynamic> action) {
    switch (action['type'] as String? ?? '') {
      case 'setState':
        final updates = action['set'] as Map<String, dynamic>?;
        if (updates != null) _store.setAll(updates);
      case 'socketSend':
        final id  = action['id']      as String?;
        final msg = action['message'] as String?;
        if (id != null && msg != null) _sockets?.send(id, msg);
      case 'httpTrigger':
        final id = action['id'] as String?;
        if (id != null) _http?.startById(id);
      case 'showSnackBar':
        _showSnackBar(action);
      case 'hideSnackBar':
        _messenger?.hideCurrentSnackBar();
      case 'showDialog':
        _showDialogAction(action);
      case 'closeDialog':
        if (_context != null && _context!.mounted) Navigator.of(_context!).pop();
      case 'showBottomSheet':
        _showBottomSheetAction(action);
      case 'closeBottomSheet':
        if (_context != null && _context!.mounted) Navigator.of(_context!).pop();
      case 'showDatePicker':
        _showDatePickerAction(action);
      case 'showTimePicker':
        _showTimePickerAction(action);
      case 'showColorPicker':
        _showColorPickerAction(action);
      case 'showFilePicker':
        _showFilePickerAction(action);
    }
  }

  void _showSnackBar(Map<String, dynamic> d) {
    if (_messenger == null) return;

    final duration   = (d['duration'] as num?)?.toInt() ?? 4000;
    final behavior   = d['behavior'] == 'fixed'
        ? SnackBarBehavior.fixed
        : SnackBarBehavior.floating;
    final radius     = parseNum(d['borderRadius']);

    SnackBarAction? snackAction;
    final actionData = d['action'] as Map<String, dynamic>?;
    if (actionData != null) {
      final label       = actionData['label'] as String? ?? 'OK';
      final innerAction = actionData['action'] as Map<String, dynamic>?;
      snackAction = SnackBarAction(
        label:           label,
        textColor:       parseColor(actionData['textColor']),
        backgroundColor: parseColor(actionData['backgroundColor']),
        onPressed:       () { if (innerAction != null) _dispatch(innerAction); },
      );
    }

    _messenger!.showSnackBar(SnackBar(
      content:         Text(
        d['message']?.toString() ?? '',
        style: parseTextStyle(d['textStyle'] as Map<String, dynamic>?),
      ),
      duration:        Duration(milliseconds: duration),
      backgroundColor: parseColor(d['backgroundColor']),
      behavior:        behavior,
      width:           parseNum(d['width']),
      margin:          parseEdgeInsets(d['margin']),
      padding:         parseEdgeInsets(d['padding']),
      elevation:       parseNum(d['elevation']),
      shape:           radius != null
          ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))
          : null,
      action:          snackAction,
      dismissDirection: d['dismissDirection'] == 'none'
          ? DismissDirection.none
          : DismissDirection.down,
    ));
  }

  void _showDialogAction(Map<String, dynamic> d) {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;

    final variant             = d['variant'] as String? ?? 'alert';
    final barrierDismissible  = d['barrierDismissible'] as bool? ?? true;
    final barrierColor        = parseColor(d['barrierColor']);
    final radius              = parseNum(d['borderRadius']);

    showDialog<void>(
      context:             ctx,
      barrierDismissible:  barrierDismissible,
      barrierColor:        barrierColor,
      builder: (dialogCtx) => ActionDispatcher(
        dispatch: _dispatch,
        child: _buildDialog(d, variant, radius, dialogCtx),
      ),
    );
  }

  Widget _buildDialog(
    Map<String, dynamic> d,
    String variant,
    double? radius,
    BuildContext dialogCtx,
  ) {
    final shape = radius != null
        ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))
        : null;
    final bgColor    = parseColor(d['backgroundColor']);
    final elevation  = parseNum(d['elevation']);
    final titleText  = d['title'] as String?;
    final titleStyle = parseTextStyle(d['titleStyle'] as Map<String, dynamic>?);
    final insetPad   = parseEdgeInsets(d['insetPadding']) as EdgeInsets?;
    final contentPad = parseEdgeInsets(d['contentPadding']);

    final titleWidget = titleText != null
        ? Text(titleText, style: titleStyle)
        : (d['titleWidget'] != null ? buildWidget(d['titleWidget']) : null);

    // Action buttons at the bottom
    final rawActions  = (d['actions'] as List<dynamic>?) ?? [];
    final actionWidgets = rawActions.map((a) {
      final am      = a as Map<String, dynamic>;
      final label   = am['label'] as String? ?? '';
      final act     = am['action'] as Map<String, dynamic>?;
      final style   = parseTextStyle(am['labelStyle'] as Map<String, dynamic>?);
      return TextButton(
        onPressed: () {
          if (act != null) _dispatch(act);
          // Auto-close unless action is another showDialog or explicitly suppressed
          if (act?['type'] != 'showDialog' && am['autoClose'] != false) {
            if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
          }
        },
        child: Text(label, style: style),
      );
    }).toList();

    switch (variant) {
      case 'simple':
        final rawOptions = (d['options'] as List<dynamic>?) ?? [];
        return SimpleDialog(
          title:           titleWidget,
          backgroundColor: bgColor,
          elevation:       elevation,
          shape:           shape,
          insetPadding:    insetPad ?? const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          children: rawOptions.map((o) {
            final om    = o as Map<String, dynamic>;
            final act   = om['action'] as Map<String, dynamic>?;
            return SimpleDialogOption(
              onPressed: () {
                if (act != null) _dispatch(act);
                if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              },
              child: buildWidget(om['child'] ?? {'type': 'text', 'value': om['label']?.toString() ?? ''}),
            );
          }).toList(),
        );

      case 'custom':
        return Dialog(
          backgroundColor: bgColor,
          elevation:       elevation,
          shape:           shape,
          insetPadding:    insetPad ?? const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          child: d['content'] != null ? buildWidget(d['content']) : const SizedBox.shrink(),
        );

      default: // alert
        return AlertDialog(
          title:           titleWidget,
          content:         d['message'] != null
              ? Text(d['message'].toString(),
                  style: parseTextStyle(d['messageStyle'] as Map<String, dynamic>?))
              : (d['content'] != null ? buildWidget(d['content']) : null),
          actions:         actionWidgets,
          backgroundColor: bgColor,
          elevation:       elevation,
          shape:           shape,
          contentPadding:  contentPad,
          insetPadding:    insetPad ?? const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          scrollable:      d['scrollable'] as bool? ?? false,
          actionsAlignment: _parseMainAxisAlignment(d['actionsAlignment']),
        );
    }
  }

  void _showFilePickerAction(Map<String, dynamic> d) async {
    final stateKey     = d['stateKey'] as String?;
    final allowedTypes = (d['allowedTypes'] as List<dynamic>?)
        ?.map((e) => e.toString()).toList() ?? [];
    final path = await osascriptPick(
      allowedTypes:  allowedTypes,
      allowMultiple: d['allowMultiple'] as bool? ?? false,
      selectFolder:  d['selectFolder']  as bool? ?? false,
    );
    if (path == null) return;
    if (stateKey != null) _store.set(stateKey, path);
    final action = d['onSelected'] as Map<String, dynamic>?;
    if (action != null) _dispatch(action);
  }

  void _showColorPickerAction(Map<String, dynamic> d) {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;
    final radius = parseNum(d['borderRadius']) ?? 16.0;
    showDialog<void>(
      context: ctx,
      barrierDismissible: d['barrierDismissible'] as bool? ?? true,
      builder: (dialogCtx) => ActionDispatcher(
        dispatch: _dispatch,
        child: AlertDialog(
          title: d['title'] != null ? Text(d['title'].toString()) : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          backgroundColor: parseColor(d['backgroundColor']),
          content: buildWidget({
            'type':             'colorPicker',
            'value':            d['value'],
            'stateKey':         d['stateKey'],
            'colors':           d['colors'],
            'size':             d['size'],
            'spacing':          d['spacing'],
            'shape':            d['shape'],
            'showHexInput':     d['showHexInput'] ?? true,
            'selectedBorderColor': d['selectedBorderColor'],
            'onChanged':        d['onSelected'],
          }),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(d['closeText'] as String? ?? 'Done'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePickerAction(Map<String, dynamic> d) async {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;

    final now       = DateTime.now();
    final initial   = _parseDate(d['initialDate']) ?? now;
    final first     = _parseDate(d['firstDate'])   ?? DateTime(1900);
    final last      = _parseDate(d['lastDate'])     ?? DateTime(2100);
    final stateKey  = d['stateKey'] as String?;

    final initialMode = d['initialDatePickerMode'] == 'year'
        ? DatePickerMode.year
        : DatePickerMode.day;
    final entryMode = d['initialEntryMode'] == 'input'
        ? DatePickerEntryMode.input
        : DatePickerEntryMode.calendar;

    final picked = await showDatePicker(
      context:                ctx,
      initialDate:            initial.isAfter(last) ? last : initial.isBefore(first) ? first : initial,
      firstDate:              first,
      lastDate:               last,
      initialDatePickerMode:  initialMode,
      initialEntryMode:       entryMode,
      helpText:               d['helpText']      as String?,
      cancelText:             d['cancelText']    as String?,
      confirmText:            d['confirmText']   as String?,
      fieldHintText:          d['fieldHintText'] as String?,
      fieldLabelText:         d['fieldLabelText'] as String?,
      barrierDismissible:     d['barrierDismissible'] as bool? ?? true,
      barrierColor:           parseColor(d['barrierColor']),
    );

    if (picked == null) return;
    final formatted = _formatDate(picked, d['format'] as String?);
    if (stateKey != null) _store.set(stateKey, formatted);
    final action = d['onSelected'] as Map<String, dynamic>?;
    if (action != null) _dispatch(action);
  }

  void _showTimePickerAction(Map<String, dynamic> d) async {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;

    final stateKey    = d['stateKey'] as String?;
    final rawInitial  = d['initialTime']?.toString() ?? '00:00';
    final parts       = rawInitial.split(':');
    final hour        = int.tryParse(parts.isNotEmpty ? parts[0] : '0') ?? 0;
    final minute      = int.tryParse(parts.length > 1  ? parts[1] : '0') ?? 0;

    final entryMode = d['initialEntryMode'] == 'input'
        ? TimePickerEntryMode.input
        : TimePickerEntryMode.dial;

    final picked = await showTimePicker(
      context:          ctx,
      initialTime:      TimeOfDay(hour: hour, minute: minute),
      initialEntryMode: entryMode,
      helpText:         d['helpText']    as String?,
      cancelText:       d['cancelText']  as String?,
      confirmText:      d['confirmText'] as String?,
      barrierDismissible: d['barrierDismissible'] as bool? ?? true,
      barrierColor:     parseColor(d['barrierColor']),
    );

    if (picked == null) return;
    final use24h  = d['use24Hour'] as bool? ?? true;
    final formatted = use24h
        ? '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}'
        : picked.format(ctx);
    if (stateKey != null) _store.set(stateKey, formatted);
    final action = d['onSelected'] as Map<String, dynamic>?;
    if (action != null) _dispatch(action);
  }

  DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s == 'today' || s == 'now') return DateTime.now();
    return DateTime.tryParse(s);
  }

  String _formatDate(DateTime d, String? format) {
    // Minimal format support: yyyy, MM, dd
    final f = format ?? 'yyyy-MM-dd';
    return f
        .replaceAll('yyyy', d.year.toString().padLeft(4, '0'))
        .replaceAll('MM',   d.month.toString().padLeft(2, '0'))
        .replaceAll('dd',   d.day.toString().padLeft(2, '0'))
        .replaceAll('yy',   (d.year % 100).toString().padLeft(2, '0'));
  }

  void _showBottomSheetAction(Map<String, dynamic> d) {
    final ctx = _context;
    if (ctx == null || !ctx.mounted) return;

    final modal       = d['modal']            as bool? ?? true;
    final radius      = parseNum(d['borderRadius']);
    final bgColor     = parseColor(d['backgroundColor']);
    final elevation   = parseNum(d['elevation']);
    final enableDrag  = d['enableDrag']       as bool? ?? true;
    final isDismissible = d['isDismissible']  as bool? ?? true;
    final isScrollControlled = d['isScrollControlled'] as bool? ?? false;
    final showDragHandle = d['showDragHandle'] as bool? ?? false;
    final useSafeArea = d['useSafeArea']      as bool? ?? false;
    final barrierColor = parseColor(d['barrierColor']);
    final constraints = d['maxHeight'] != null
        ? BoxConstraints(maxHeight: parseNum(d['maxHeight'])!)
        : null;

    final shape = radius != null
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
          )
        : null;

    Widget content = ActionDispatcher(
      dispatch: _dispatch,
      child: d['content'] != null
          ? buildWidget(d['content'])
          : const SizedBox.shrink(),
    );

    if (modal) {
      showModalBottomSheet<void>(
        context:             ctx,
        backgroundColor:     bgColor,
        elevation:           elevation,
        shape:               shape,
        enableDrag:          enableDrag,
        isDismissible:       isDismissible,
        isScrollControlled:  isScrollControlled,
        showDragHandle:      showDragHandle,
        useSafeArea:         useSafeArea,
        barrierColor:        barrierColor,
        constraints:         constraints,
        builder:             (_) => content,
      );
    } else {
      Scaffold.of(ctx).showBottomSheet(
        backgroundColor: bgColor,
        elevation:       elevation,
        shape:           shape,
        enableDrag:      enableDrag,
        showDragHandle:  showDragHandle,
        constraints:     constraints,
        (_) => content,
      );
    }
  }

  MainAxisAlignment? _parseMainAxisAlignment(dynamic v) {
    const map = {
      'start':        MainAxisAlignment.start,
      'end':          MainAxisAlignment.end,
      'center':       MainAxisAlignment.center,
      'spaceBetween': MainAxisAlignment.spaceBetween,
      'spaceAround':  MainAxisAlignment.spaceAround,
      'spaceEvenly':  MainAxisAlignment.spaceEvenly,
    };
    return map[v?.toString()];
  }

  @override
  void dispose() {
    _processor?.dispose();
    _sockets?.dispose();
    _http?.dispose();
    _eventBus.close();
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _messenger = ScaffoldMessenger.of(context);
    _context   = context;
    final appBarData       = widget.data['appBar']              as Map<String, dynamic>?;
    final sliverAppBarData = widget.data['sliverAppBar']        as Map<String, dynamic>?;
    final appData          = widget.data['app']                 as Map<String, dynamic>?;
    final bottomNavJson    = widget.data['bottomNavigationBar'];
    final bg               = parseColor(appData?['backgroundColor']) ?? Colors.black;

    final tabBarData = appBarData?['bottom'] as Map<String, dynamic>?;
    final tabCount   = tabBarData?['type'] == 'tabBar'
        ? (tabBarData?['tabs'] as List?)?.length ?? 0
        : 0;

    final useSliverAppBar = sliverAppBarData != null;

    Widget scaffold = Theme(
      data: buildAppTheme(appData),
      child: Scaffold(
        backgroundColor: bg,
        appBar: useSliverAppBar
            ? null
            : (appBarData != null ? buildAppBar(appBarData) : null),
        drawer: buildDrawer(widget.data['drawer']),
        floatingActionButton: buildFab(widget.data['floatingActionButton']),
        floatingActionButtonLocation: parseFabLocation(
          (widget.data['floatingActionButton'] as Map<String, dynamic>?)?['location'],
        ),
        bottomNavigationBar: buildBottomNav(
          json:         bottomNavJson,
          currentIndex: _bottomNavIndex,
          onTap:        (i) => setState(() => _bottomNavIndex = i),
        ),
        body: StreamBuilder<Map<String, dynamic>>(
          initialData: _store.snapshot,
          stream:      _store.stream,
          builder: (_, snap) {
            final state    = snap.data ?? _store.snapshot;
            final bodyJson = resolveTemplates(widget.data['body'], state);

            Widget body;
            if (useSliverAppBar) {
              body = CustomScrollView(
                slivers: [
                  buildSliverAppBar(sliverAppBarData),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: buildBody(bodyJson),
                  ),
                ],
              );
            } else if (tabCount > 0) {
              body = TabBarView(
                children: List.generate(tabCount, (_) => const SizedBox.expand()),
              );
            } else {
              body = buildBody(bodyJson);
            }

            final railJson = widget.data['navigationRail'];
            if (railJson != null) {
              body = buildNavigationRailScaffold(
                json:         railJson,
                currentIndex: _railIndex,
                onTap:        (i) => setState(() => _railIndex = i),
                body:         body,
              );
            }

            return ActionDispatcher(dispatch: _dispatch, child: body);
          },
        ),
      ),
    );

    return tabCount > 0 && !useSliverAppBar
        ? DefaultTabController(length: tabCount, child: scaffold)
        : scaffold;
  }
}
