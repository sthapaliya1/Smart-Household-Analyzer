import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../model/user_settings.dart';

/// Reads and writes the private data of one signed-in account.
///
/// Every account's data lives under users/{uid}:
///
///   users/{uid}                    email, createdAt, settings
///   users/{uid}/{collection}/{id}  future user inputs (readings, appliances...)
///
/// firestore.rules only lets the owner of {uid} read or write these paths,
/// so build every Firestore path for user data through this class.
///
/// The built-in demo dataset is not stored here. It comes from the FastAPI
/// backend and stays shared by every account.
class UserDataService {
  static const String usersCollection = 'users';

  final FirebaseFirestore _db;

  UserDataService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  /// The account's own document: users/{uid}.
  DocumentReference<Map<String, dynamic>> userDocument(String uid) {
    return _db.collection(usersCollection).doc(uid);
  }

  /// A private subcollection for future user inputs, for example
  /// userCollection(uid, 'readings') is users/{uid}/readings.
  CollectionReference<Map<String, dynamic>> userCollection(
    String uid,
    String name,
  ) {
    return userDocument(uid).collection(name);
  }

  /// Live updates of the account's document. Emits from the local cache
  /// first, then again whenever the server copy changes.
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchUserDocument(
    String uid,
  ) {
    return userDocument(uid).snapshots();
  }

  /// Creates users/{uid} for an account that has no document yet.
  /// Missing settings read as the defaults. Merging keeps any settings
  /// that were saved before this document was created.
  Future<void> createUserDocument(User user) {
    return userDocument(user.uid).set({
      'email': user.email,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Saves the account's settings. Creates the document if it is missing.
  Future<void> saveSettings(String uid, UserSettings settings) {
    return userDocument(
      uid,
    ).set({'settings': settings.toMap()}, SetOptions(merge: true));
  }

  /// Reads the settings out of a users/{uid} snapshot.
  static UserSettings settingsFrom(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    return UserSettings.fromMap(snapshot.data()?['settings']);
  }
}
