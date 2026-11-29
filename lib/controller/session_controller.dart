import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../model/user_settings.dart';
import '../services/user_data_service.dart';
import '../view/app_theme.dart';
import 'auth_controller.dart';

/// Tracks who is signed in and keeps their saved settings applied.
///
/// When an account signs in, its users/{uid} document is loaded from
/// Firestore and its dark mode setting is applied. When it signs out,
/// the listener stops and the app returns to the defaults, so the next
/// account starts from its own saved settings.
class SessionController extends ChangeNotifier {
  // How long to wait for saved settings before showing the app with the
  // defaults, for example on a new device with no connection. Settings
  // that arrive later are still applied.
  static const Duration _settingsWaitLimit = Duration(seconds: 5);

  final FirebaseAuth _auth;
  final UserDataService _data;

  SessionController({FirebaseAuth? auth, UserDataService? dataService})
    : _auth = auth ?? FirebaseAuth.instance,
      _data = dataService ?? UserDataService();

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _settingsSubscription;
  Timer? _settingsWaitTimer;

  User? _user;
  UserSettings _settings = UserSettings.defaults;
  bool _authChecked = false;
  bool _settingsLoaded = false;
  bool _authFailed = false;

  User? get user => _user;
  UserSettings get settings => _settings;

  /// False until Firebase reports whether someone is signed in.
  bool get authChecked => _authChecked;

  /// False while a signed-in account's settings are still loading.
  bool get settingsLoaded => _settingsLoaded;

  bool get authFailed => _authFailed;

  /// Starts listening for sign in and sign out. Call once at startup.
  void start() {
    _authSubscription ??= _auth.authStateChanges().listen(
      _onAuthChanged,
      onError: (Object error) {
        debugPrint('Auth state error: $error');
        _authFailed = true;
        _authChecked = true;
        notifyListeners();
      },
    );
  }

  void _onAuthChanged(User? newUser) {
    _stopWatchingSettings();

    _user = newUser;
    currentUser = newUser;
    _authChecked = true;
    _authFailed = false;

    if (newUser == null) {
      _applySettings(UserSettings.defaults);
      _settingsLoaded = true;
      notifyListeners();
      return;
    }

    // Show the account's own settings, not the previous account's.
    _applySettings(UserSettings.defaults);
    _settingsLoaded = false;
    notifyListeners();

    final uid = newUser.uid;

    _settingsWaitTimer = Timer(_settingsWaitLimit, () {
      if (_user?.uid == uid && !_settingsLoaded) {
        debugPrint('Saved settings are slow to load; using defaults for now.');
        _settingsLoaded = true;
        notifyListeners();
      }
    });

    _settingsSubscription = _data
        .watchUserDocument(uid)
        .listen(
          (snapshot) => _onUserDocument(newUser, snapshot),
          onError: (Object error) {
            // Usually means Firestore is not set up yet or the rules
            // rejected the read. Keep the app usable with the defaults.
            debugPrint('Could not load settings for $uid: $error');
            if (_user?.uid == uid) {
              _settingsLoaded = true;
              notifyListeners();
            }
          },
        );
  }

  void _onUserDocument(
    User owner,
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    if (_user?.uid != owner.uid) return;

    if (!snapshot.exists) {
      // Only create the document once the server confirms it is missing,
      // not when the local cache is simply empty.
      if (!snapshot.metadata.isFromCache) {
        _data.createUserDocument(owner).catchError((Object error) {
          debugPrint('Could not create user document: $error');
        });
      } else {
        return; // Wait for the server's answer.
      }
    }

    _applySettings(UserDataService.settingsFrom(snapshot));
    _settingsLoaded = true;
    notifyListeners();
  }

  void _applySettings(UserSettings settings) {
    _settings = settings;
    darkModeNotifier.value = settings.darkMode;
  }

  /// Flips dark mode and saves it to the signed-in account.
  void toggleDarkMode() => setDarkMode(!_settings.darkMode);

  void setDarkMode(bool value) {
    final updated = _settings.copyWith(darkMode: value);

    // Apply right away; Firestore syncs in the background.
    _applySettings(updated);
    notifyListeners();

    final uid = _user?.uid;
    if (uid == null) return;

    _data.saveSettings(uid, updated).catchError((Object error) {
      debugPrint('Could not save settings for $uid: $error');
    });
  }

  /// Stops reading this account's data, then signs out.
  Future<void> signOut() async {
    _stopWatchingSettings();
    await firebaseSignOut();
  }

  void _stopWatchingSettings() {
    _settingsWaitTimer?.cancel();
    _settingsWaitTimer = null;
    _settingsSubscription?.cancel();
    _settingsSubscription = null;
  }

  @override
  void dispose() {
    _stopWatchingSettings();
    _authSubscription?.cancel();
    super.dispose();
  }
}

/// The app's single session, started in main().
final SessionController sessionController = SessionController();
