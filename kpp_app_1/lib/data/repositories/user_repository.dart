import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

/// Профілі користувачів у колекції users (документ users/{uid}).
class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// Повертає профіль або null, якщо документ ще не створено.
  Future<UserProfile?> get(String uid) async {
    final doc = await _users.doc(uid).get();
    final data = doc.data();
    return data == null ? null : UserProfile.fromMap(uid, data);
  }

  /// Створює профіль під час реєстрації.
  Future<void> create(UserProfile profile) => _users.doc(profile.uid).set({
        ...profile.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });

  /// Оновлює окремі поля профілю.
  Future<void> update(String uid, Map<String, Object?> fields) =>
      _users.doc(uid).update(fields);
}
