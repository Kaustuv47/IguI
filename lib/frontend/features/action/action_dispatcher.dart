import 'package:flutter/material.dart';

typedef ActionCallback = void Function(Map<String, dynamic> action);

/// InheritedWidget that carries the action dispatch function down the widget
/// tree so button widgets can trigger actions without threading callbacks
/// through every builder function.
///
/// Wrap the body content in RenderedScreen:
/// ```dart
/// ActionDispatcher(dispatch: _dispatch, child: buildBody(bodyJson))
/// ```
///
/// In a button widget:
/// ```dart
/// onPressed: () => ActionDispatcher.of(context)?.call(actionJson)
/// ```
class ActionDispatcher extends InheritedWidget {
  final ActionCallback dispatch;

  const ActionDispatcher({
    super.key,
    required this.dispatch,
    required super.child,
  });

  static ActionCallback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ActionDispatcher>()?.dispatch;

  @override
  bool updateShouldNotify(ActionDispatcher old) => dispatch != old.dispatch;
}
