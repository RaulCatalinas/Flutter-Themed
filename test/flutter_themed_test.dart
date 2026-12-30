import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_themed/flutter_themed.dart';
import 'package:material_ui/material_ui.dart';

class FakeStorage implements ThemeStorageAdapter {
  String? saved;
  bool failSave = false;

  @override
  Future<void> saveTheme(String themeName) async {
    if (failSave) throw StateError('save failed');
    saved = themeName;
  }

  @override
  Future<String?> loadTheme() async => saved;
}

void addTheme(String name, {Brightness brightness = Brightness.light}) {
  Themed.createTheme(
    name: name,
    primaryColor: Colors.teal,
    secondaryColor: Colors.indigo,
    brightness: brightness,
  );
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final storage = FakeStorage();
  late String restoredName;

  // initialize() only takes effect once per test file.
  setUpAll(() async {
    addTheme('restored');
    storage.saved = 'restored';
    await Themed.initialize(storageAdapter: storage);
    restoredName = Themed.currentThemeName;
  });

  setUp(() async {
    Themed.stopFollowingOsTheme();
    storage.failSave = false;
    await Themed.clearCustomThemes();
    await Themed.setDefaultLightTheme();
    Themed.setBrightnessThemes(light: 'light', dark: 'dark');
  });

  test('initialize restores a saved custom theme', () {
    expect(restoredName, 'restored');
  });

  group('createTheme', () {
    test('uses readable colors over primary and secondary', () async {
      Themed.createTheme(
        name: 'amber',
        primaryColor: Colors.amber,
        secondaryColor: Colors.indigo,
        brightness: Brightness.light,
      );
      await Themed.setTheme('amber');

      final scheme = Themed.currentTheme.colorScheme;
      expect(scheme.onPrimary, Colors.black);
      expect(scheme.onSecondary, Colors.white);
    });

    test('rejects invalid or duplicated names', () {
      addTheme('ocean');

      for (final name in ['', 'my theme', 'Light', 'dark', 'ocean']) {
        expect(() => addTheme(name), throwsArgumentError, reason: name);
      }
    });

    test('rejects a negative borderRadius', () {
      expect(
        () => Themed.createTheme(
          name: 'bad',
          primaryColor: Colors.teal,
          secondaryColor: Colors.indigo,
          brightness: Brightness.light,
          borderRadius: -1,
        ),
        throwsArgumentError,
      );
    });
  });

  test('createThemeFromData keeps the given ThemeData', () async {
    final data = ThemeData.dark();
    Themed.createThemeFromData(name: 'data', themeData: data);
    await Themed.setTheme('data');

    expect(Themed.currentTheme, same(data));
  });

  group('switching and persistence', () {
    test('setTheme saves the name', () async {
      await Themed.setDefaultDarkTheme();
      expect(storage.saved, 'dark');
    });

    test('setTheme ignores unknown names', () async {
      await Themed.setTheme('missing');
      expect(Themed.currentThemeName, 'light');
      expect(storage.saved, 'light');
    });

    test('a save error reaches the caller and later saves work', () async {
      storage.failSave = true;
      await expectLater(Themed.setDefaultDarkTheme(), throwsStateError);
      expect(Themed.currentThemeName, 'dark');

      storage.failSave = false;
      await Themed.setDefaultLightTheme();
      expect(storage.saved, 'light');
    });

    test('toggleTheme maps a dark custom theme to dark', () async {
      addTheme('night', brightness: Brightness.dark);
      await Themed.setTheme('night');
      await Themed.toggleTheme();

      expect(Themed.currentThemeName, 'dark');
    });

    test('removing the active theme falls back and saves', () async {
      addTheme('night', brightness: Brightness.dark);
      await Themed.setTheme('night');
      await Themed.removeTheme('night');

      expect(Themed.hasTheme('night'), isFalse);
      expect(Themed.currentThemeName, 'dark');
      expect(storage.saved, 'dark');
    });

    test('built-in themes cannot be removed', () {
      expect(Themed.removeTheme('light'), throwsArgumentError);
    });

    test('toggleTheme uses the configured pair', () async {
      addTheme('day');
      addTheme('night', brightness: Brightness.dark);
      Themed.setBrightnessThemes(light: 'day', dark: 'night');

      await Themed.toggleTheme();
      expect(Themed.currentThemeName, 'night');

      await Themed.toggleTheme();
      expect(Themed.currentThemeName, 'day');
    });

    test('brightness getters work with custom themes', () async {
      addTheme('night', brightness: Brightness.dark);
      await Themed.setTheme('night');

      expect(Themed.isDarkBrightness, isTrue);
      expect(Themed.isLightBrightness, isFalse);
    });
  });

  test('setBrightnessThemes rejects missing or mismatched themes', () {
    addTheme('day');

    for (final dark in ['missing', 'day']) {
      expect(
        () => Themed.setBrightnessThemes(light: 'light', dark: dark),
        throwsArgumentError,
        reason: dark,
      );
    }
  });

  group('followOsTheme', () {
    Future<void> setOs(Brightness brightness) async {
      binding.platformDispatcher.platformBrightnessTestValue = brightness;
      await pumpEventQueue();
    }

    tearDown(() {
      Themed.stopFollowingOsTheme();
      binding.platformDispatcher.clearPlatformBrightnessTestValue();
    });

    test('follows changes until stopped', () async {
      final changes = <String>[];
      await setOs(Brightness.light);
      await Themed.followOsTheme(onThemeChanged: changes.add);

      await setOs(Brightness.dark);
      expect(Themed.currentThemeName, 'dark');
      expect(changes, ['dark']);

      Themed.stopFollowingOsTheme();
      await setOs(Brightness.light);
      expect(Themed.currentThemeName, 'dark');
      expect(Themed.isFollowingOsTheme, isFalse);
    });

    test('uses the configured pair', () async {
      addTheme('night', brightness: Brightness.dark);
      Themed.setBrightnessThemes(light: 'light', dark: 'night');
      await setOs(Brightness.dark);

      await Themed.setOsTheme();
      expect(Themed.currentThemeName, 'night');

      await Themed.followOsTheme();
      await setOs(Brightness.light);
      expect(Themed.currentThemeName, 'light');

      await setOs(Brightness.dark);
      expect(Themed.currentThemeName, 'night');
    });

    test('reports save errors through onError', () async {
      final errors = <Object>[];
      await setOs(Brightness.light);
      await Themed.followOsTheme(onError: (error, _) => errors.add(error));

      storage.failSave = true;
      await setOs(Brightness.dark);

      expect(errors.single, isStateError);
    });
  });
}
