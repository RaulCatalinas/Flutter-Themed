# Flutter Themed

A simple, plug-and-play theme management library for Flutter with optional persistence and zero configuration required.

## Features

- ✨ **Zero Configuration** — Works out of the box with built-in light and dark themes.
- 🎨 **Unlimited Custom Themes** — Create as many themes as you need with a simple API.
- 🚀 **Drop-in Replacement** — Replace `MaterialApp` with `ThemedApp`.
- 🔀 **Router Support** — Full compatibility with `MaterialApp.router` via `ThemedApp.router`.
- 💾 **Optional Persistence** — Save and restore theme preferences using your preferred storage solution.
- 📱 **System Theme Support** — Automatically follow the device's light and dark mode.

## Getting Started

### Installation

Add the following dependencies to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_themed: ^3.1.0
  material_ui: ^1.12.0
```

Then run:

```bash
flutter pub get
```

## Quick Start

The simplest implementation: replace `MaterialApp` with `ThemedApp`.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_themed/flutter_themed.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemedApp(
      title: 'My App',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Theme Manager'),
          actions: [
            IconButton(
              icon: const Icon(Icons.palette),
              onPressed: () => Themed.toggleTheme(),
            ),
          ],
        ),
        body: Center(
          child: Text('Current theme: ${Themed.currentThemeName}'),
        ),
      ),
    );
  }
}
```

That's it! Your application now supports light and dark themes, and you can switch between them programmatically.

## Router Support

`ThemedApp.router` is a drop-in replacement for `MaterialApp.router`.

It works with any `RouterConfig` implementation, including `go_router` and `auto_route`. Flutter Themed does not depend on any routing package.

For this example, add `go_router` to your project:

```bash
flutter pub add go_router
```

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_themed/flutter_themed.dart';
import 'package:go_router/go_router.dart';

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
  ],
);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemedApp.router(
      title: 'My App',
      routerConfig: _router,
    );
  }
}
```

`HomePage` represents your application's home screen.

## Storage Adapter (Optional)

Flutter Themed supports optional persistence through `ThemeStorageAdapter`.

Implement this interface using your preferred storage solution, such as SharedPreferences, Hive, GetStorage, SQLite, or a custom implementation.

```dart
import 'package:flutter_themed/flutter_themed.dart';

class MyThemeStorage implements ThemeStorageAdapter {
  String? _savedTheme;

  @override
  Future<void> saveTheme(String themeName) async {
    // Save the theme name using your preferred storage solution.
    _savedTheme = themeName;
  }

  @override
  Future<String?> loadTheme() async {
    // Return the previously saved theme name, or null if none exists.
    return _savedTheme;
  }
}
```

The example above uses in-memory storage for demonstration purposes. It does not persist data between application restarts.

Initialize Flutter Themed before calling `runApp`:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Themed.initialize(
    storageAdapter: MyThemeStorage(),
  );

  runApp(const MyApp());
}
```

**Note:**

- The storage adapter is completely optional.
- Without an adapter, Flutter Themed works normally but does not persist theme preferences.
- `WidgetsFlutterBinding.ensureInitialized()` is necessary before initialization when your storage implementation relies on Flutter plugins that need the binding.
- Custom themes must be registered before initialization if you want to restore them from persistent storage.

## Custom Themes

Create multiple themes with `Themed.createTheme()`.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_themed/flutter_themed.dart';

void main() async {
  // Register custom themes before initialization so they can be restored.
  Themed.createTheme(
    name: 'ocean',
    primaryColor: const Color(0xFF006994),
    secondaryColor: const Color(0xFF4A90A4),
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF0F8FF),
  );

  Themed.createTheme(
    name: 'forest',
    primaryColor: const Color(0xFF2E7D32),
    secondaryColor: const Color(0xFF66BB6A),
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF1A2F1A),
    borderRadius: 12,
  );

  Themed.createTheme(
    name: 'rose',
    primaryColor: Colors.pink,
    secondaryColor: Colors.pinkAccent,
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.pink[50],
    borderRadius: 20,
  );

  await Themed.initialize();

  runApp(const MyApp());
}
```

You can access all registered themes through `Themed.availableThemes` and switch between them using `Themed.setTheme()`.

## Creating Custom Themes

Flutter Themed provides two ways to create custom themes.

### Simplified Theme Creation

Use `createTheme()` for a quick setup with the most common customization options.

Only four parameters are required:

```dart
Themed.createTheme(
  name: 'my_theme',
  primaryColor: Colors.blue,
  secondaryColor: Colors.blueAccent,
  brightness: Brightness.light,

  // Optional customization:
  surfaceColor: Colors.white,
  scaffoldBackgroundColor: Colors.grey[50],
  fontFamily: 'Roboto',
  borderRadius: 16,
  useMaterial3: true,
);
```

### Full Theme Customization

Use `createThemeFromData()` when you need complete control over the theme.

It accepts a standard Flutter `ThemeData` instance, allowing you to configure any supported theme property.

```dart
Themed.createThemeFromData(
  name: 'my_custom_theme',
  themeData: ThemeData(
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.purple,
      brightness: Brightness.dark,
    ),
    cardTheme: CardThemeData(
      color: Colors.grey[900],
    ),
  ),
);
```

## System Theme

Flutter Themed can apply the device's current brightness or automatically follow changes to the system theme.

### Apply System Theme Once

```dart
await Themed.setOsTheme();
```

This applies the light or dark theme according to the current system brightness. By default, these are the built-in `light` and `dark` themes.

### Choose the Light and Dark Themes

Use `setBrightnessThemes()` to make `toggleTheme()`, `setOsTheme()` and `followOsTheme()` use your own themes:

```dart
// Both themes must already be registered, with the matching brightness.
Themed.setBrightnessThemes(light: 'ocean', dark: 'forest');
```

The built-in themes remain available. This setting is not persisted, so call it on every app start.

### Follow System Theme Changes

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_themed/flutter_themed.dart';

await Themed.followOsTheme(
  onThemeChanged: (themeName) {
    debugPrint('Theme changed to: $themeName');
  },
  onError: (error, stackTrace) {
    debugPrint('Theme error: $error');
  },
);
```

`followOsTheme()` applies the current system theme and automatically updates it whenever the device's brightness changes.

Both callbacks are optional and support synchronous or asynchronous functions.

`onThemeChanged` is called when a subsequent system brightness change causes the active theme to change. It is not called just because `followOsTheme()` initially applies the current system theme.

To stop following system brightness changes:

```dart
Themed.stopFollowingOsTheme();
```

You can also check whether system theme observation is active:

```dart
bool isFollowing = Themed.isFollowingOsTheme;
```

## API Reference

The following examples assume that `material_ui.dart` and `flutter_themed.dart` are imported. They are illustrative snippets and may depend on application-specific widgets or variables.

### ThemedApp Widget

`ThemedApp` is a drop-in replacement for `MaterialApp` that automatically updates the application when the active theme changes.

```dart
ThemedApp(
  title: 'My App',
  home: const HomePage(),
  routes: {
    '/settings': (context) => const SettingsPage(),
  },
)
```

`ThemedApp.router` provides the equivalent functionality for applications using Flutter's Router API.

```dart
ThemedApp.router(
  title: 'My App',
  routerConfig: myRouter,
)
```

**Important:** Do not configure `theme`, `darkTheme`, or `themeMode` manually. Flutter Themed manages the active theme.

### Themed Methods and Properties

```dart
// Initialize (optional unless using persistence).
await Themed.initialize();

// Create a custom theme.
Themed.createTheme(
  name: 'custom',
  primaryColor: Colors.purple,
  secondaryColor: Colors.purpleAccent,
  brightness: Brightness.dark,
);

// Create a theme from ThemeData.
Themed.createThemeFromData(
  name: 'custom_data',
  themeData: ThemeData.dark(),
);

// Switch themes.
await Themed.setTheme('custom');

// Choose the themes used for light and dark.
Themed.setBrightnessThemes(light: 'light', dark: 'custom');

// Toggle between light and dark.
await Themed.toggleTheme();

// Apply the current system theme once.
await Themed.setOsTheme();

// Follow system theme changes.
await Themed.followOsTheme();

// Stop following system theme changes.
Themed.stopFollowingOsTheme();

// Switch to built-in themes.
await Themed.setDefaultLightTheme();
await Themed.setDefaultDarkTheme();

// Get available themes.
List<String> themes = Themed.availableThemes;

// Get the current theme name and ThemeData.
String currentName = Themed.currentThemeName;
ThemeData currentTheme = Themed.currentTheme;

// Check whether a theme exists.
bool exists = Themed.hasTheme('ocean');

// Check the brightness of the active theme, built-in or custom.
bool isDark = Themed.isDarkBrightness;
bool isLight = Themed.isLightBrightness;

// Check whether a custom theme is active.
bool isCustom = Themed.isCustomTheme;

// Check whether a specific custom theme is active.
bool isActive = Themed.isActiveCustomTheme('ocean');

// Remove a custom theme.
await Themed.removeTheme('custom');

// Remove all custom themes.
await Themed.clearCustomThemes();
```

## Best Practices

### 1. Register Custom Themes Before Initialization

If you use persistence, register custom themes before calling `initialize()`. This allows Flutter Themed to restore previously selected custom themes.

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Themed.createTheme(
    name: 'custom',
    primaryColor: Colors.purple,
    secondaryColor: Colors.purpleAccent,
    brightness: Brightness.dark,
  );

  await Themed.initialize(
    storageAdapter: MyThemeStorage(),
  );

  runApp(const MyApp());
}
```

### 2. Use Descriptive Theme Names

Choose clear and meaningful identifiers for your themes.

```dart
// Avoid.
Themed.createTheme(name: 'theme1', ...);

// Recommended.
Themed.createTheme(name: 'ocean_breeze', ...);
```

Theme names cannot contain whitespace, must be unique, and cannot use the reserved names `light` or `dark`.

### 3. Provide Visual Feedback

Show users which theme is currently active.

```dart
ListTile(
  title: Text(themeName),
  trailing: Themed.currentThemeName == themeName
      ? const Icon(Icons.check)
      : null,
  onTap: () async {
    try {
      await Themed.setTheme(themeName);
    } catch (error) {
      debugPrint('Failed to save theme: $error');
    }
  },
)
```

`setTheme()` updates the active theme before persisting the selection. If persistence fails, the theme remains active, but the returned future completes with an error.

### 4. Access Theme Data Anywhere

You can access the active theme without needing a `BuildContext`.

```dart
// Using Flutter Themed.
final isDark = Themed.isDarkBrightness;

// Using Flutter's standard API inside a widget.
final primaryColor = Theme.of(context).colorScheme.primary;
```

Use `Themed.currentTheme` when you need direct access to the active `ThemeData`. Use `Theme.of(context)` when working inside a widget and accessing the theme inherited from the widget tree.

## FAQ

### How does persistence work?

Flutter Themed supports persistence when you provide a `ThemeStorageAdapter`.

**If an adapter is provided:**

- The selected theme is saved whenever it changes.
- The previously saved theme is restored during initialization.
- If no theme was saved, the built-in light theme is selected.
- If the saved theme is not registered, the built-in light theme is selected.

**If no adapter is provided:**

- Theme preferences are not persisted.
- The application starts with the built-in light theme unless another theme is selected.

### Can I use it without SharedPreferences?

Yes! Flutter Themed does not depend on any particular storage solution.

You can use any implementation of `ThemeStorageAdapter`, including SharedPreferences, Hive, GetStorage, SQLite, or your own storage system.

You can also use Flutter Themed without persistence.

### Does it work with MaterialApp.router?

Yes! Use `ThemedApp.router` as a replacement for `MaterialApp.router`.

It accepts Flutter's `RouterConfig` and does not depend on any routing package.

### Can I change themes programmatically?

Absolutely! Use `Themed.setTheme('themeName')` from anywhere in your application. No `BuildContext` is required.

### Can I override the built-in light and dark themes?

No. The built-in `light` and `dark` themes are reserved and cannot be replaced or removed.

You can create unlimited custom themes instead, such as `ocean`, `sunset`, or `my_dark`.

### Can I follow the device's system theme?

Yes! Use `Themed.followOsTheme()` to apply the current system brightness and automatically react to subsequent changes.

Use `Themed.stopFollowingOsTheme()` when you no longer want to observe system brightness changes.

## Roadmap

Future features under consideration:

- 🔄 Customizable theme transitions and animations.
- 🎨 Built-in theme presets.
- 🌙 Automatic dark mode scheduling.
- 🎯 Theme inheritance.

## Contributing

Contributions are welcome! Feel free to submit a Pull Request.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## Support

If you encounter any issues or have questions, please [open an issue](https://github.com/RaulCatalinas/Flutter-Themed/issues) on GitHub.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for a list of changes in each version.