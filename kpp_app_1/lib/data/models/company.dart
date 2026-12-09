/// Компанія роботодавця. Один роботодавець має одну компанію,
/// тому ідентифікатор документа компанії збігається з uid власника.
class Company {
  const Company({
    required this.id,
    required this.ownerId,
    required this.name,
    this.city = '',
    this.website = '',
    this.email = '',
    this.description = '',
  });

  final String id;
  final String ownerId;
  final String name;
  final String city;
  final String website;
  final String email;
  final String description;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  Company copyWith({
    String? name,
    String? city,
    String? website,
    String? email,
    String? description,
  }) {
    return Company(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      city: city ?? this.city,
      website: website ?? this.website,
      email: email ?? this.email,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'name': name,
        'city': city,
        'website': website,
        'email': email,
        'description': description,
      };

  factory Company.fromMap(String id, Map<String, dynamic> json) => Company(
        id: id,
        ownerId: json['ownerId'] as String,
        name: json['name'] as String,
        city: json['city'] as String? ?? '',
        website: json['website'] as String? ?? '',
        email: json['email'] as String? ?? '',
        description: json['description'] as String? ?? '',
      );
}
