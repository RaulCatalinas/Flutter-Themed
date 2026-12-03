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