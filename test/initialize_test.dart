import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_themed/flutter_themed.dart';

// Separate file: initialize() is cached for the whole test file.
class FlakyStorage implements ThemeStorageAdapter {
  bool fail = true;

  @override
  Future<void> saveTheme(String themeName) async {}

  @override
  Future<String?> loadTheme() async {
    if (fail) throw StateError('load failed');
    return 'not_registered';
  }
}

void main() {
  test('initialize can be retried and falls back to light', () async {
    final storage = FlakyStorage();

    await expectLater(
      Themed.initialize(storageAdapter: storage),
      throwsStateError,
    );

    storage.fail = false;
    await Themed.initialize(storageAdapter: storage);

    expect(Themed.currentThemeName, 'light');
  });
}
