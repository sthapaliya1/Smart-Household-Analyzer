import 'package:flutter_test/flutter_test.dart';

import 'package:smart_household_analyzer/model/user_settings.dart';

void main() {
  group('UserSettings', () {
    test('defaults to light mode', () {
      expect(UserSettings.defaults.darkMode, isFalse);
    });

    test('round-trips through a Firestore map', () {
      const settings = UserSettings(darkMode: true);
      expect(UserSettings.fromMap(settings.toMap()).darkMode, isTrue);
    });

    test('falls back to defaults for missing or bad data', () {
      expect(UserSettings.fromMap(null).darkMode, isFalse);
      expect(UserSettings.fromMap(<String, dynamic>{}).darkMode, isFalse);
      expect(UserSettings.fromMap({'darkMode': 'yes'}).darkMode, isFalse);
    });

    test('copyWith changes only what is given', () {
      const settings = UserSettings(darkMode: true);
      expect(settings.copyWith().darkMode, isTrue);
      expect(settings.copyWith(darkMode: false).darkMode, isFalse);
    });
  });
}
