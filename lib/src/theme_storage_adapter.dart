import 'dart:async' show FutureOr;

/// Interface for implementing custom theme storage solutions.
///
/// Implement this interface to persist theme preferences using your
/// preferred storage mechanism (SharedPreferences, Hive, GetStorage, etc.).
abstract class ThemeStorageAdapter {
  /// Saves the selected theme name to persistent storage.
  ///
  /// Called automatically whenever the theme changes via [Themed.setTheme]
  /// or [Themed.toggleTheme].
  FutureOr<void> saveTheme(String themeName);

  /// Loads the previously saved theme name from persistent storage.
  ///
  /// Called once during [Themed.initialize]. Return `null` if no
  /// theme was previously saved.
  FutureOr<String?> loadTheme();
}
