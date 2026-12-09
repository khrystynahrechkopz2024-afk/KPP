import 'user_role.dart';

/// Дані профілю користувача.
///
/// Обліковий запис — у Firebase Authentication, дані профілю (роль, ім'я,
/// телефон, місто, фото) — у документі users/{uid} у Cloud Firestore.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.role,
    this.name = '',
    this.phone = '',
    this.city = '',
    this.photoUrl,
  });

  final String uid;
  final String email;
  final UserRole role;
  final String name;
  final String phone;
  final String city;
  final String? photoUrl;

  /// Ініціали для аватара без фото.
  String get initials {
    final source = name.trim().isNotEmpty ? name.trim() : email;
    final parts = source.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  /// Ім'я для привітання (перше слово імені або частина email).
  String get firstName {
    if (name.trim().isNotEmpty) return name.trim().split(' ').first;
    return email.split('@').first;
  }

  UserProfile copyWith({
    String? name,
    String? phone,
    String? city,
    String? photoUrl,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      role: role,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  Map<String, dynamic> toMap() => {
        'email': email,
        'role': role.name,
        'name': name,
        'phone': phone,
        'city': city,
        'photoUrl': photoUrl,
      };

  factory UserProfile.fromMap(String uid, Map<String, dynamic> json) =>
      UserProfile(
        uid: uid,
        email: json['email'] as String? ?? '',
        role: UserRole.fromName(json['role'] as String?),
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        city: json['city'] as String? ?? '',
        photoUrl: json['photoUrl'] as String?,
      );
}
