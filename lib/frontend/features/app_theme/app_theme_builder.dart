import 'package:flutter/material.dart';
import '../../parser/helpers.dart';

/// Builds the isolated [ThemeData] for a rendered app from the `"app"` JSON key.
///
/// ```json
/// "app": {
///   "backgroundColor": "#0D0D1A",
///   "seedColor":       "#7C83FD",
///   "brightness":      "dark",
///   "fontFamily":      "Roboto",
///   "useMaterial3":    true,
///   "colorScheme": {
///     "primary":         "#7C83FD",
///     "onPrimary":       "#FFFFFF",
///     "secondary":       "#4ADE80",
///     "onSecondary":     "#000000",
///     "surface":         "#1E1E38",
///     "onSurface":       "#E0E0FF",
///     "error":           "#FB923C",
///     "onError":         "#000000"
///   }
/// }
/// ```
///
/// Falls back to a neutral grey seed with dark brightness when keys are absent,
/// preventing igui's own theme from bleeding into the rendered app.
ThemeData buildAppTheme(Map<String, dynamic>? app) {
  final brightness = _parseBrightness(app?['brightness']) ?? Brightness.dark;
  final fontFamily = app?['fontFamily'] as String?;
  final useMaterial3 = app?['useMaterial3'] as bool? ?? true;

  final colorSchemeJson = app?['colorScheme'] as Map<String, dynamic>?;
  final seedColor = parseColor(app?['seedColor']) ?? Colors.grey;

  ColorScheme colorScheme;

  if (colorSchemeJson != null) {
    // Full manual color scheme — seedColor still used as fallback for unspecified slots
    final base = ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);
    colorScheme = base.copyWith(
      primary:        parseColor(colorSchemeJson['primary']),
      onPrimary:      parseColor(colorSchemeJson['onPrimary']),
      primaryContainer:   parseColor(colorSchemeJson['primaryContainer']),
      onPrimaryContainer: parseColor(colorSchemeJson['onPrimaryContainer']),
      secondary:      parseColor(colorSchemeJson['secondary']),
      onSecondary:    parseColor(colorSchemeJson['onSecondary']),
      secondaryContainer:   parseColor(colorSchemeJson['secondaryContainer']),
      onSecondaryContainer: parseColor(colorSchemeJson['onSecondaryContainer']),
      tertiary:       parseColor(colorSchemeJson['tertiary']),
      onTertiary:     parseColor(colorSchemeJson['onTertiary']),
      surface:        parseColor(colorSchemeJson['surface']),
      onSurface:      parseColor(colorSchemeJson['onSurface']),
      error:          parseColor(colorSchemeJson['error']),
      onError:        parseColor(colorSchemeJson['onError']),
      outline:        parseColor(colorSchemeJson['outline']),
      shadow:         parseColor(colorSchemeJson['shadow']),
    );
  } else {
    colorScheme = ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);
  }

  return ThemeData(
    colorScheme:  colorScheme,
    useMaterial3: useMaterial3,
    fontFamily:   fontFamily,
    brightness:   brightness,
  );
}

Brightness? _parseBrightness(dynamic v) {
  if (v == null) return null;
  return v.toString() == 'light' ? Brightness.light : Brightness.dark;
}
