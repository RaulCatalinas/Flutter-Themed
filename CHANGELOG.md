# Changelog

## 1.0.0

- Initial version.

## 1.0.0+1

- Updated documentation.

## 1.0.0+2

- Updated documentation.

## 1.0.0+3

- Improved package description for clarity.

## 1.1.0

### Added
- `isDarkMode` — returns `true` if the built-in dark theme is active
- `isLightMode` — returns `true` if the built-in light theme is active
- `isCustomTheme` — returns `true` if a custom theme is currently active
- `isActiveCustomTheme(String name)` — returns `true` if the specified custom theme is currently active

### Changed
- `toggleTheme` now switches to the nearest built-in theme based on `Brightness` when a custom theme is active, instead of always defaulting to light

## 1.2.0

### Added
- `ThemedApp.router` — named constructor that wraps `MaterialApp.router`, enabling full compatibility with any `RouterConfig` implementation (go_router, auto_route, etc.)
- No dependency on any routing package — `flutter_themed` uses Flutter's native `RouterConfig` interface

### Changed
- Updated FAQ: `ThemedApp` now supports both `MaterialApp` and `MaterialApp.router`

## 1.3.0

### Added
- `followOsTheme({void Function(String themeName)? onThemeChanged})` — starts reacting to OS brightness changes automatically, switching between 'light' and 'dark' whenever the system theme changes. Applies the current OS theme immediately on call. Optional `onThemeChanged` callback is invoked after each automatic switch with the new theme name.
- `stopFollowingOsTheme()` — stops reacting to OS brightness changes. The theme remains unchanged until manually switched.
- `isFollowingOsTheme` — returns `true` if `followOsTheme` has been called and Themed is actively reacting to OS brightness changes.
- `ThemedApp(colorScheme:)` / `ThemedApp.router(colorScheme:)` — optional `ColorScheme` parameter that overrides the color scheme of the active theme while keeping all other theme properties intact.
- `setDefaultDarkTheme()` — convenience method, equivalent to `setTheme('dark')`.
- `setDefaultLightTheme()` — convenience method, equivalent to `setTheme('light')`.

## 2.0.0

### Breaking changes
- Minimum Flutter version is now **3.50.0** (Dart 3.14). Apps on older Flutter versions must stay on `flutter_themed ^1.3.0`.
- Material types now come from `package:material_ui` instead of `package:flutter/material.dart`, following the deprecation of the Material and Cupertino libraries bundled with Flutter 3.50. This affects the public API: `Themed.currentTheme` (`ThemeData`), `ThemedApp(colorScheme:)` / `ThemedApp.router(colorScheme:)` (`ColorScheme`) and the `MaterialApp` wrapped by `ThemedApp` and `ThemedApp.router`.

### Migration
- Add `material_ui` to your app and replace `import 'package:flutter/material.dart'` with `import 'package:material_ui/material_ui.dart'` in the files that use `flutter_themed`.
- Update your dependency to `flutter_themed: ^2.0.0`.
- See Flutter's official migration guide for `material_ui`.

### Changed
- Added `material_ui` (`^1.12.0`) as a dependency.
- Updated README examples to use `material_ui` imports.

## 3.0.0

### Breaking changes
- Removed `package:flutter_themed/themed_app.dart`. Import
  `package:flutter_themed/flutter_themed.dart` instead.
- Removed `ThemedApp(colorScheme:)`. Use a custom theme instead.
- Simplified `createTheme`. Removed parameters: `backgroundColor`,
  `appBarColor`, `cardColor`, `dividerColor`, `iconColor`, `textColor`,
  `hintColor`, `disabledColor`, `errorColor`, `buttonColor`, `elevation`,
  `fabColor`, `inputFillColor`, `inputBorderColor`, `fontWeight`,
  `headlineStyle`, `bodyStyle`, `buttonTextStyle` and `useRippleEffect`.
- `setTheme`, `toggleTheme`, `removeTheme`, `clearCustomThemes`,
  `setDefaultLightTheme`, `setDefaultDarkTheme`, `setOsTheme` and
  `followOsTheme` now return `Future<void>`.
- Invalid arguments now throw `ArgumentError`. Theme names cannot be
  empty or contain whitespace.
- `ThemedApp.routes`, `navigatorObservers` and `supportedLocales` are no
  longer nullable. The default supported locale is now `en_US`.

### Added
- `createThemeFromData` for full `ThemeData` customization.
- `onError` callback in `followOsTheme`.
- More `MaterialApp` parameters in `ThemedApp` and `ThemedApp.router`.

### Changed
- `createTheme` now builds its colors with `ColorScheme.fromSeed`, choosing
  black or white for `onPrimary` and `onSecondary`. Existing themes may
  look different.
- `ThemeStorageAdapter` methods now return `FutureOr`, so implementations
  can be synchronous or asynchronous. Code that calls them directly should
  `await` the result.
- `title` is now optional in `ThemedApp`.
- Removing the active custom theme switches to the built-in theme with
  the same brightness.

### Fixed
- `initialize` now falls back to `light`, including the theme name, when
  the saved theme is not registered.

### Migration
- Use `createThemeFromData` for options removed from `createTheme`.
- Await theme-changing methods to know when the theme has been persisted
  and to handle storage errors.
- Rename themes that contain whitespace. Previously saved names with
  spaces will fall back to `light`.

## 3.1.0

### Added
- `setBrightnessThemes` to choose the light and dark themes used by
  `toggleTheme`, `setOsTheme` and `followOsTheme`.
- `isDarkBrightness` and `isLightBrightness` getters, which also work with
  custom themes.

### Deprecated
- `isDarkMode` and `isLightMode`. Use `isDarkBrightness` and
  `isLightBrightness` instead. Unlike the old getters, they are also `true`
  for custom themes. The old ones will be removed in 4.0.0.