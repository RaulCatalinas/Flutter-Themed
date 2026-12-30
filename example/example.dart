import 'package:flutter_themed/flutter_themed.dart';
import 'package:material_ui/material_ui.dart';

// ============================================================================
// STORAGE ADAPTER (Optional - use your preferred storage)
// ============================================================================

/// Demonstration only: this implementation stores the theme in memory.
///
/// Replace it with persistent storage to survive application restarts.
class MyThemeStorage implements ThemeStorageAdapter {
  String? _savedTheme;

  @override
  Future<void> saveTheme(String themeName) async {
    _savedTheme = themeName;

    // Replace with your storage logic:
    // - SharedPreferences: await prefs.setString('theme', themeName)
    // - Hive: await box.put('theme', themeName)
    // - GetStorage: await storage.write('theme', themeName)
  }

  @override
  Future<String?> loadTheme() async {
    return _savedTheme;
  }
}

// ============================================================================
// MAIN
// ============================================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register custom themes before initialization so they can be restored.
  Themed.createTheme(
    name: 'ocean',
    primaryColor: const Color(0xFF006994),
    secondaryColor: const Color(0xFF4A90A4),
    brightness: Brightness.light,
    borderRadius: 16,
  );

  Themed.createTheme(
    name: 'sunset',
    primaryColor: Colors.deepOrange,
    secondaryColor: Colors.amber,
    brightness: Brightness.light,
  );

  // Full customization using ThemeData.
  Themed.createThemeFromData(
    name: 'midnight',
    themeData: ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: Brightness.dark,
      ),
      cardTheme: CardThemeData(color: const Color(0xFF20243A)),
    ),
  );

  // Themes used by toggleTheme, setOsTheme and followOsTheme.
  Themed.setBrightnessThemes(light: 'ocean', dark: 'midnight');

  await Themed.initialize(
    storageAdapter: MyThemeStorage(),
    // Remove the storageAdapter parameter if you don't need persistence.
  );

  runApp(const MyApp());
}

// ============================================================================
// OS THEME FOLLOWING (Optional)
// ============================================================================
//
// Follow the device's system brightness:
//
// await Themed.followOsTheme(
//   onThemeChanged: (themeName) {
//     debugPrint('OS switched theme to: $themeName');
//   },
//   onError: (error, stackTrace) {
//     debugPrint('Theme error: $error');
//   },
// );
//
// Stop following system brightness changes:
//
// Themed.stopFollowingOsTheme();
//
// Check whether system brightness is being observed:
//
// debugPrint('${Themed.isFollowingOsTheme}');

// ============================================================================
// STANDARD USAGE — ThemedApp (drop-in for MaterialApp)
// ============================================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemedApp(title: 'Theme Manager Demo', home: const HomePage());
  }
}

// ============================================================================
// ROUTER USAGE — ThemedApp.router (drop-in for MaterialApp.router)
// ============================================================================
//
// Uncomment and adapt to use ThemedApp.router:
//
// import 'package:go_router/go_router.dart';
//
// final _router = GoRouter(
//   routes: [
//     GoRoute(
//       path: '/',
//       builder: (context, state) => const HomePage(),
//     ),
//   ],
// );
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return ThemedApp.router(
//       title: 'Theme Manager Demo',
//       routerConfig: _router,
//     );
//   }
// }

// ============================================================================
// HOME PAGE
// ============================================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<void> _runThemeAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stackTrace) {
      debugPrint('Theme operation failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _toggleOsFollowing() async {
    if (Themed.isFollowingOsTheme) {
      Themed.stopFollowingOsTheme();
    } else {
      try {
        await Themed.followOsTheme(
          onThemeChanged: (themeName) {
            debugPrint('OS switched theme to: $themeName');
          },
          onError: (error, stackTrace) {
            debugPrint('Theme error: $error');
          },
        );
      } catch (error, stackTrace) {
        debugPrint('Could not follow OS theme: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeData>(
      valueListenable: Themed.instance.themeNotifier,
      builder: (context, theme, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Theme Manager'),
            actions: [
              IconButton(
                icon: Icon(
                  theme.brightness == Brightness.light
                      ? Icons.dark_mode
                      : Icons.light_mode,
                ),
                tooltip: 'Toggle light/dark theme',
                onPressed: () {
                  _runThemeAction(Themed.toggleTheme);
                },
              ),
              IconButton(
                icon: const Icon(Icons.wb_sunny),
                tooltip: 'Switch to light theme',
                onPressed: () {
                  _runThemeAction(Themed.setDefaultLightTheme);
                },
              ),
              IconButton(
                icon: const Icon(Icons.nightlight_round),
                tooltip: 'Switch to dark theme',
                onPressed: () {
                  _runThemeAction(Themed.setDefaultDarkTheme);
                },
              ),
              IconButton(
                icon: Icon(
                  Themed.isFollowingOsTheme
                      ? Icons.brightness_auto
                      : Icons.brightness_medium,
                ),
                tooltip: Themed.isFollowingOsTheme
                    ? 'Stop following OS theme'
                    : 'Follow OS theme',
                onPressed: _toggleOsFollowing,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ------------------------------------------------------------
              // Current theme information
              // ------------------------------------------------------------

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.palette,
                        size: 64,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        Themed.currentThemeName.toUpperCase(),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),

                      // Theme state properties.
                      _ThemeStateRow(
                        label: 'isDarkBrightness',
                        value: Themed.isDarkBrightness,
                      ),
                      _ThemeStateRow(
                        label: 'isLightBrightness',
                        value: Themed.isLightBrightness,
                      ),
                      _ThemeStateRow(
                        label: 'isCustomTheme',
                        value: Themed.isCustomTheme,
                      ),
                      _ThemeStateRow(
                        label: 'isFollowingOsTheme',
                        value: Themed.isFollowingOsTheme,
                      ),

                      if (Themed.isCustomTheme)
                        _ThemeStateRow(
                          label:
                              'isActiveCustomTheme("${Themed.currentThemeName}")',
                          value: Themed.isActiveCustomTheme(
                            Themed.currentThemeName,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ------------------------------------------------------------
              // Available themes
              // ------------------------------------------------------------
              Text(
                'Available Themes',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),

              ...Themed.availableThemes.map((themeName) {
                final isCurrent = Themed.currentThemeName == themeName;

                return Card(
                  child: ListTile(
                    leading: Icon(
                      _getIcon(themeName),
                      color: isCurrent
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    title: Text(themeName),
                    trailing: isCurrent ? const Icon(Icons.check_circle) : null,
                    onTap: () {
                      _runThemeAction(() => Themed.setTheme(themeName));
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  IconData _getIcon(String themeName) {
    return switch (themeName.toLowerCase()) {
      'light' => Icons.wb_sunny,
      'dark' => Icons.nightlight_round,
      'ocean' => Icons.water,
      'sunset' => Icons.wb_twilight,
      'midnight' => Icons.dark_mode,
      _ => Icons.palette,
    };
  }
}

// ============================================================================
// HELPER WIDGET
// ============================================================================

class _ThemeStateRow extends StatelessWidget {
  final String label;
  final bool value;

  const _ThemeStateRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Icon(
            value ? Icons.check_circle : Icons.cancel,
            color: value ? Colors.green : Colors.red,
            size: 20,
          ),
        ],
      ),
    );
  }
}
