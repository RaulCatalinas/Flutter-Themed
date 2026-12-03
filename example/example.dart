import 'package:material_ui/material_ui.dart';
import 'package:flutter_themed/flutter_themed.dart';
import 'package:flutter_themed/themed_app.dart';

// ============================================================================
// STORAGE ADAPTER (Optional - use your preferred storage)
// ============================================================================

/// Implement ThemeStorageAdapter with your preferred storage solution:
/// - SharedPreferences: await prefs.setString('theme', themeName)
/// - Hive: await box.put('theme', themeName)
/// - GetStorage: await storage.write('theme', themeName)
/// - Or any other storage you prefer
class MyThemeStorage implements ThemeStorageAdapter {
  String? _savedTheme;

  @override
  Future<void> saveTheme(String themeName) async {
    _savedTheme = themeName;
    // Replace with your storage logic
  }

  @override
  Future<String?> loadTheme() async {
    return _savedTheme;
    // Replace with your storage logic
  }
}

void main() async {
  // Only necessary if you use native plugins:
  WidgetsFlutterBinding.ensureInitialized();

  await Themed.initialize(
    storageAdapter:
        MyThemeStorage(), // Remove the storageAdapter parameter if you don't need persistence.
  );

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

  runApp(const MyApp());
}

// ============================================================================
// OS THEME FOLLOWING (Optional)
// ============================================================================
//
// Call followOsTheme() anywhere after initialization to automatically switch
// between 'light' and 'dark' when the OS brightness changes.
// The optional onThemeChanged callback fires after each automatic switch.
//
// Themed.followOsTheme(
//   onThemeChanged: (themeName) {
//     // e.g. persist the new theme name to SharedPreferences
//     print('OS switched theme to: $themeName');
//   },
// );
//
// Stop reacting to OS changes at any time:
// Themed.stopFollowingOsTheme();
//
// Check if Themed is currently following the OS:
// print(Themed.isFollowingOsTheme); // true / false

// ============================================================================
// STANDARD USAGE — ThemedApp (drop-in for MaterialApp)
// ============================================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemedApp(
      title: 'Theme Manager Demo',
      home: const HomePage(),
      // Optional: override the active theme's color scheme
      // colorScheme: ColorScheme.light(
      //   primary: Color(0xFF00E676),
      //   secondary: Color(0xFF69F0AE),
      // ),
    );
  }
}

// ============================================================================
// ROUTER USAGE — ThemedApp.router (drop-in for MaterialApp.router)
// Works with go_router, auto_route, or any RouterConfig implementation.
// flutter_themed has no dependency on any routing package.
// ============================================================================

// Uncomment and adapt to use ThemedApp.router:
//
// import 'package:go_router/go_router.dart';
//
// final _router = GoRouter(
//   routes: [
//     GoRoute(path: '/', builder: (context, state) => const HomePage()),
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
//       // Optional: override the active theme's color scheme
//       // colorScheme: ColorScheme.dark(
//       //   primary: Color(0xFF00E676),
//       //   secondary: Color(0xFF69F0AE),
//       // ),
//     );
//   }
// }

// ============================================================================
// HOME PAGE
// ============================================================================

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme Manager'),
        actions: [
          IconButton(
            icon: Icon(
              Themed.currentTheme.brightness == Brightness.light
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            tooltip: 'Toggle light/dark theme',
            onPressed: () => Themed.toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.wb_sunny),
            tooltip: 'Switch to light theme',
            onPressed: () => Themed.setDefaultLightTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.nightlight_round),
            tooltip: 'Switch to dark theme',
            onPressed: () => Themed.setDefaultDarkTheme(),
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
            onPressed: () {
              if (Themed.isFollowingOsTheme) {
                Themed.stopFollowingOsTheme();
              } else {
                Themed.followOsTheme(
                  onThemeChanged: (themeName) {
                    print('OS switched theme to: $themeName');
                  },
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ----------------------------------------------------------------
          // Current theme info
          // ----------------------------------------------------------------
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.palette,
                    size: 64,
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    Themed.currentThemeName.toUpperCase(),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  // --------------------------------------------------------
                  // Theme state properties
                  // --------------------------------------------------------
                  _ThemeStateRow(
                    label: 'isDarkMode',
                    value: Themed.isDarkMode,
                  ),
                  _ThemeStateRow(
                    label: 'isLightMode',
                    value: Themed.isLightMode,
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

          // ----------------------------------------------------------------
          // Available themes list
          // ----------------------------------------------------------------
          Text(
            'Available Themes',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          ...Themed.availableThemes.map((theme) {
            final isCurrent = Themed.currentThemeName == theme;
            return Card(
              child: ListTile(
                leading: Icon(
                  _getIcon(theme),
                  color: isCurrent ? Theme.of(context).primaryColor : null,
                ),
                title: Text(theme),
                trailing: isCurrent ? const Icon(Icons.check_circle) : null,
                onTap: () => Themed.setTheme(theme),
              ),
            );
          }),
        ],
      ),
    );
  }

  IconData _getIcon(String theme) {
    return switch (theme.toLowerCase()) {
      'light' => Icons.wb_sunny,
      'dark' => Icons.nightlight_round,
      'ocean' => Icons.water,
      'sunset' => Icons.wb_twilight,
      _ => Icons.palette,
    };
  }
}

// ============================================================================
// Helper widget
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
