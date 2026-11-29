/// Preferences saved for one account in Firestore at users/{uid}.settings.
///
/// To add a new preference: add a field, give it a default in the
/// constructor, and read/write it in fromMap and toMap.
class UserSettings {
  final bool darkMode;

  const UserSettings({this.darkMode = false});

  /// Used before an account has saved anything, and after sign out.
  static const UserSettings defaults = UserSettings();

  /// Builds settings from the Firestore map. Missing or wrongly typed
  /// values fall back to the defaults.
  factory UserSettings.fromMap(Object? map) {
    if (map is! Map) return defaults;

    final darkMode = map['darkMode'];

    return UserSettings(
      darkMode: darkMode is bool ? darkMode : defaults.darkMode,
    );
  }

  Map<String, dynamic> toMap() => {'darkMode': darkMode};

  UserSettings copyWith({bool? darkMode}) {
    return UserSettings(darkMode: darkMode ?? this.darkMode);
  }
}
