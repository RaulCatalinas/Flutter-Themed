import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_themed/flutter_themed.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

GoRouter _buildRouter({String initialLocation = '/'}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: Text('Home')),
      ),
      GoRoute(
        path: '/second',
        builder: (context, state) =>
            const Scaffold(body: Text('Second Screen')),
      ),
    ],
  );
  addTearDown(router.dispose);
  return router;
}

Future<void> _pumpRouterApp(
  WidgetTester tester, {
  GoRouter? router,
  String? fontFamily,
}) async {
  await tester.pumpWidget(
    ThemedApp.router(
      title: 'Test App',
      fontFamily: fontFamily,
      routerConfig: router ?? _buildRouter(),
    ),
  );
  await tester.pumpAndSettle();
}

ThemeData _themeAt(WidgetTester tester, String text) =>
    Theme.of(tester.element(find.text(text)));

void main() {
  setUpAll(Themed.initialize);

  // Not awaited on purpose: the changes apply synchronously, and awaiting a
  // future created inside a previous testWidgets zone can hang.
  setUp(() {
    Themed.setDefaultLightTheme();
    Themed.clearCustomThemes();
  });

  group('ThemedApp.router', () {
    testWidgets('builds with MaterialApp.router', (tester) async {
      await _pumpRouterApp(tester);

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('reacts to theme changes', (tester) async {
      await _pumpRouterApp(tester);
      expect(_themeAt(tester, 'Home').brightness, Brightness.light);

      Themed.setTheme('dark');
      await tester.pumpAndSettle();

      expect(_themeAt(tester, 'Home').brightness, Brightness.dark);
    });

    testWidgets('applies custom theme colors', (tester) async {
      Themed.createTheme(
        name: 'custom',
        primaryColor: Colors.purple,
        secondaryColor: Colors.amber,
        brightness: Brightness.light,
      );
      Themed.setTheme('custom');

      await _pumpRouterApp(tester);

      final scheme = _themeAt(tester, 'Home').colorScheme;
      expect(scheme.primary, Colors.purple);
      expect(scheme.secondary, Colors.amber);
    });

    testWidgets('applies fontFamily', (tester) async {
      await _pumpRouterApp(tester, fontFamily: 'Roboto');

      expect(
        _themeAt(tester, 'Home').textTheme.bodyLarge?.fontFamily,
        'Roboto',
      );
    });

    testWidgets('keeps the theme during navigation', (tester) async {
      Themed.setTheme('dark');
      final router = _buildRouter();
      await _pumpRouterApp(tester, router: router);

      router.go('/second');
      await tester.pumpAndSettle();

      expect(_themeAt(tester, 'Second Screen').brightness, Brightness.dark);
    });

    testWidgets('renders the initial route', (tester) async {
      await _pumpRouterApp(
        tester,
        router: _buildRouter(initialLocation: '/second'),
      );

      expect(find.text('Second Screen'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
    });
  });

  group('ThemedApp', () {
    testWidgets('uses and follows the active theme', (tester) async {
      await tester.pumpWidget(
        const ThemedApp(home: Scaffold(body: Text('Home'))),
      );
      expect(_themeAt(tester, 'Home').brightness, Brightness.light);

      Themed.setTheme('dark');
      await tester.pumpAndSettle();

      expect(_themeAt(tester, 'Home').brightness, Brightness.dark);
    });
  });
}
