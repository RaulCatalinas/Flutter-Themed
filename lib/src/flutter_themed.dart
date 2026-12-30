import 'dart:async' show FutureOr, unawaited;

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:material_ui/material_ui.dart'
    show
        BorderRadius,
        Brightness,
        CardThemeData,
        Color,
        Colors,
        ColorScheme,
        ElevatedButton,
        ElevatedButtonThemeData,
        ErrorDescription,
        FlutterError,
        FlutterErrorDetails,
        InputDecorationTheme,
        OutlineInputBorder,
        OutlinedButton,
        OutlinedButtonThemeData,
        RoundedRectangleBorder,
        ThemeData,
        ValueNotifier,
        WidgetsBinding,
        WidgetsBindingObserver;

import 'theme_storage_adapter.dart' show ThemeStorageAdapter;

class _ThemeBrightnessObserver extends WidgetsBindingObserver {
  bool isObserving = false;
  FutureOr<void> Function(String themeName)? onThemeChanged;
  FutureOr<void> Function(Object error, StackTrace stackTrace)? onError;

  @override
  void didChangePlatformBrightness() {
    unawaited(_handleBrightnessChange());
  }

  Future<void> _handleBrightnessChange() async {
    try {
      final themeName = Themed._getOsThemeName();

      if (themeName == Themed.currentThemeName) return;
      if (!Themed._applyTheme(themeName)) return;

      try {
        await Themed._persistTheme(themeName);
      } catch (error, stackTrace) {
        await _reportError(error, stackTrace);
      }

      try {
        await onThemeChanged?.call(themeName);
      } catch (error, stackTrace) {
        await _reportError(error, stackTrace);
      }
    } catch (error, stackTrace) {
      await _reportError(error, stackTrace);
    }
  }

  Future<void> _reportError(Object error, StackTrace stackTrace) async {
    final callback = onError;

    if (callback == null) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'flutter_themed',
        ),
      );

      return;
    }

    try {
      await callback(error, stackTrace);
    } catch (callbackError, callbackStackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: callbackError,
          stack: callbackStackTrace,
          library: 'flutter_themed',
          context: ErrorDescription(
            'An error occurred in the onError callback.',
          ),
        ),
      );
    }
  }
}

/// Manages theme switching and persistence for Flutter applications.
///
/// Themed is a singleton that handles:
/// - Built-in light and dark themes
/// - Custom theme creation and management
/// - Optional theme persistence
/// - Reactive theme updates via [ValueNotifier]
class Themed {
  static final Themed _instance = Themed._internal();

  late ValueNotifier<ThemeData> themeNotifier;

  final Map<String, ThemeData> _themes = {};

  String _currentThemeName = 'light';

  static String _lightTheme = 'light';
  static String _darkTheme = 'dark';

  ThemeStorageAdapter? _storageAdapter;

  static final _brightnessObserver = _ThemeBrightnessObserver();

  static Future<void>? _initialization;

  static Future<void> _pendingPersistence = Future<void>.value();

  /// Returns the singleton instance of Themed.
  static Themed get instance => _instance;

  /// Returns the currently active [ThemeData].
  static ThemeData get currentTheme => _instance.themeNotifier.value;

  /// Returns the name of the currently active theme.
  static String get currentThemeName => _instance._currentThemeName;

  /// Returns a list of all available theme names.
  ///
  /// Includes built-in themes ('light', 'dark') and custom themes.
  static List<String> get availableThemes => _instance._themes.keys.toList();

  /// Checks if a theme with the given [name] exists.
  static bool hasTheme(String name) => _instance._themes.containsKey(name);

  /// Returns `true` if the built-in dark theme is active.
  ///
  /// Custom themes with [Brightness.dark] are not considered the built-in
  /// dark theme.
  @Deprecated('Use isDarkBrightness instead. Will be removed in 4.0.0.')
  static bool get isDarkMode => _instance._currentThemeName == 'dark';

  /// Returns `true` if the built-in light theme is active.
  ///
  /// Custom themes with [Brightness.light] are not considered the built-in
  /// light theme.
  @Deprecated('Use isLightBrightness instead. Will be removed in 4.0.0.')
  static bool get isLightMode => _instance._currentThemeName == 'light';

  /// Returns `true` if a custom theme is currently active.
  static bool get isCustomTheme =>
      !_isBuiltInThemeName(_instance._currentThemeName);

  /// Returns `true` if Themed is actively observing OS brightness changes.
  static bool get isFollowingOsTheme => _brightnessObserver.isObserving;

  /// Returns `true` if the active theme has [Brightness.dark], whether it is
  /// built-in or custom.
  static bool get isDarkBrightness =>
      currentTheme.brightness == Brightness.dark;

  /// Returns `true` if the active theme has [Brightness.light], whether it is
  /// built-in or custom.
  static bool get isLightBrightness =>
      currentTheme.brightness == Brightness.light;

  /// Returns `true` if the custom theme with the given [name] is active.
  ///
  /// Throws [ArgumentError] if [name] refers to a built-in theme.
  static bool isActiveCustomTheme(String name) {
    if (_isBuiltInThemeName(name)) {
      throw ArgumentError('Use currentThemeName for built-in themes.');
    }

    return _instance._currentThemeName == name;
  }

  factory Themed() => _instance;

  Themed._internal() {
    _themes['light'] = ThemeData.light();
    _themes['dark'] = ThemeData.dark();

    themeNotifier = ValueNotifier(_themes['light']!);
  }

  static bool _isBuiltInThemeName(String name) {
    final normalizedName = name.toLowerCase();

    return normalizedName == 'light' || normalizedName == 'dark';
  }

  static void _validateCustomThemeName(String name) {
    if (name.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Theme name cannot be empty.');
    }

    if (RegExp(r'\s').hasMatch(name)) {
      throw ArgumentError.value(
        name,
        'name',
        'Theme name cannot contain whitespace.',
      );
    }

    if (_isBuiltInThemeName(name)) {
      throw ArgumentError("Can't override default themes.");
    }

    if (hasTheme(name)) {
      throw ArgumentError(
        'Theme with name $name already exists, choose a different name.',
      );
    }
  }

  static Color _onColor(Color color) =>
      ThemeData.estimateBrightnessForColor(color) == Brightness.dark
      ? Colors.white
      : Colors.black;

  /// Initializes Themed with optional persistent storage.
  ///
  /// Should be called before [runApp].
  ///
  /// Custom themes must be registered before initialization if they need
  /// to be restored from persistent storage.
  static Future<void> initialize({ThemeStorageAdapter? storageAdapter}) {
    final currentInitialization = _initialization;

    if (currentInitialization != null) {
      return currentInitialization;
    }

    final initialization = _initialize(storageAdapter);

    final guardedInitialization = initialization.catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _initialization = null;
      Error.throwWithStackTrace(error, stackTrace);
    });

    _initialization = guardedInitialization;

    return guardedInitialization;
  }

  static Future<void> _initialize(ThemeStorageAdapter? storageAdapter) async {
    _instance._storageAdapter = storageAdapter;

    _instance._themes['light'] = ThemeData.light();
    _instance._themes['dark'] = ThemeData.dark();

    final lastTheme = await storageAdapter?.loadTheme();

    final themeName = lastTheme != null && hasTheme(lastTheme)
        ? lastTheme
        : 'light';

    _instance.themeNotifier.value = _instance._themes[themeName]!;
    _instance._currentThemeName = themeName;
  }

  /// Applies the specified theme without persisting it.
  ///
  /// Returns `false` if the theme does not exist.
  static bool _applyTheme(String name) {
    final theme = _instance._themes[name];

    if (theme == null) return false;

    _instance.themeNotifier.value = theme;
    _instance._currentThemeName = name;

    return true;
  }

  static Future<void> _persistTheme(String name) {
    final storageAdapter = _instance._storageAdapter;

    final operation = _pendingPersistence.then((_) async {
      await storageAdapter?.saveTheme(name);
    });

    _pendingPersistence = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return operation;
  }

  /// Switches to the theme with the specified [name].
  ///
  /// If a storage adapter was provided during initialization, the theme
  /// preference is automatically saved.
  ///
  /// Does nothing if the theme doesn't exist.
  static Future<void> setTheme(String name) async {
    if (!_applyTheme(name)) return;

    await _persistTheme(name);
  }

  /// Toggles between the themes set with [setBrightnessThemes].
  ///
  /// If no pair was set and a custom theme is active, switches to the
  /// built-in theme with matching brightness.
  static Future<void> toggleTheme() {
    final brightness = currentTheme.brightness;
    final hasDefaultPair = _lightTheme == 'light' && _darkTheme == 'dark';

    if (hasDefaultPair && isCustomTheme) {
      return setTheme(brightness == Brightness.dark ? 'dark' : 'light');
    }

    return setTheme(
      _themeNameFor(
        brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      ),
    );
  }

  static String _getOsThemeName() => _themeNameFor(
    SchedulerBinding.instance.platformDispatcher.platformBrightness,
  );

  /// Removes a custom theme.
  ///
  /// If the removed theme is active, switches to the built-in theme with
  /// matching brightness.
  ///
  /// Throws [ArgumentError] if attempting to remove a built-in theme.
  static Future<void> removeTheme(String name) async {
    if (_isBuiltInThemeName(name)) {
      throw ArgumentError("Can't remove default themes.");
    }

    final theme = _instance._themes.remove(name);

    if (theme == null) return;

    if (_instance._currentThemeName == name) {
      final fallbackTheme = theme.brightness == Brightness.dark
          ? 'dark'
          : 'light';

      _applyTheme(fallbackTheme);
      await _persistTheme(fallbackTheme);
    }
  }

  /// Removes all custom themes, keeping only 'light' and 'dark'.
  ///
  /// If a custom theme is active, switches to the built-in theme with
  /// matching brightness.
  static Future<void> clearCustomThemes() async {
    final currentTheme = _instance._themes[_instance._currentThemeName];

    _instance._themes.removeWhere((key, _) => key != 'light' && key != 'dark');

    if (currentTheme != null && isCustomTheme) {
      final fallbackTheme = currentTheme.brightness == Brightness.dark
          ? 'dark'
          : 'light';

      _applyTheme(fallbackTheme);
      await _persistTheme(fallbackTheme);
    }
  }

  /// Switches to the built-in dark theme.
  static Future<void> setDefaultDarkTheme() => setTheme('dark');

  /// Switches to the built-in light theme.
  static Future<void> setDefaultLightTheme() => setTheme('light');

  /// Switches to the light or dark theme matching the current OS brightness.
  ///
  /// Uses the themes set with [setBrightnessThemes], or the built-in ones
  /// by default.
  ///
  /// This is a one-shot operation. Use [followOsTheme] to react to
  /// subsequent OS brightness changes.
  static Future<void> setOsTheme() async {
    await setTheme(_getOsThemeName());
  }

  /// Starts reacting to OS brightness changes.
  ///
  /// Applies the current OS theme immediately.
  ///
  /// If [onThemeChanged] is provided, it is called after each automatic
  /// theme change, without waiting for persistence.
  ///
  /// Calling this method again replaces the previous callback.
  static Future<void> followOsTheme({
    FutureOr<void> Function(String themeName)? onThemeChanged,
    FutureOr<void> Function(Object error, StackTrace stackTrace)? onError,
  }) async {
    final observer = _brightnessObserver;

    observer.onThemeChanged = onThemeChanged;
    observer.onError = onError;

    if (!observer.isObserving) {
      WidgetsBinding.instance.addObserver(observer);
      observer.isObserving = true;
    }

    await setOsTheme();
  }

  /// Stops reacting to OS brightness changes.
  static void stopFollowingOsTheme() {
    final observer = _brightnessObserver;

    if (observer.isObserving) {
      WidgetsBinding.instance.removeObserver(observer);
      observer.isObserving = false;
    }

    observer.onThemeChanged = null;
    observer.onError = null;
  }

  /// Creates a custom theme with a simplified configuration.
  ///
  /// Required: [name], [primaryColor], [secondaryColor] and [brightness].
  ///
  /// Optional parameters allow basic customization of the color scheme,
  /// typography and component shapes.
  ///
  /// Use [createThemeFromData] for complete [ThemeData] customization.
  ///
  /// Throws [ArgumentError] if the name is empty, reserved or already used,
  /// or if [borderRadius] is invalid.
  static void createTheme({
    required String name,
    required Color primaryColor,
    required Color secondaryColor,
    required Brightness brightness,
    Color? surfaceColor,
    Color? scaffoldBackgroundColor,
    String? fontFamily,
    double? borderRadius,
    bool useMaterial3 = true,
  }) {
    _validateCustomThemeName(name);

    if (borderRadius != null && (!borderRadius.isFinite || borderRadius < 0)) {
      throw ArgumentError.value(
        borderRadius,
        'borderRadius',
        'Must be a finite, non-negative number.',
      );
    }

    final theme = ThemeData(
      useMaterial3: useMaterial3,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: brightness,
        primary: primaryColor,
        onPrimary: _onColor(primaryColor),
        secondary: secondaryColor,
        onSecondary: _onColor(secondaryColor),
        surface: surfaceColor,
      ),
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      fontFamily: fontFamily,
      cardTheme: borderRadius == null
          ? null
          : CardThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
      elevatedButtonTheme: borderRadius == null
          ? null
          : ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
              ),
            ),
      outlinedButtonTheme: borderRadius == null
          ? null
          : OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
              ),
            ),
      inputDecorationTheme: borderRadius == null
          ? null
          : InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
    );

    _instance._themes[name] = theme;
  }

  /// Creates a custom theme using the provided [ThemeData].
  ///
  /// Allows complete customization using Flutter's native theme API.
  ///
  /// Throws [ArgumentError] if the name is empty, reserved or already used.
  static void createThemeFromData({
    required String name,
    required ThemeData themeData,
  }) {
    _validateCustomThemeName(name);

    _instance._themes[name] = themeData;
  }

  /// Sets the themes used by [toggleTheme], [setOsTheme] and [followOsTheme].
  static void setBrightnessThemes({
    required String light,
    required String dark,
  }) {
    if (_instance._themes[light]?.brightness != Brightness.light ||
        _instance._themes[dark]?.brightness != Brightness.dark) {
      throw ArgumentError(
        'Both themes must be registered with the matching brightness.',
      );
    }

    _lightTheme = light;
    _darkTheme = dark;
  }

  static String _themeNameFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final name = isDark ? _darkTheme : _lightTheme;

    if (hasTheme(name)) return name;

    return isDark ? 'dark' : 'light';
  }
}
