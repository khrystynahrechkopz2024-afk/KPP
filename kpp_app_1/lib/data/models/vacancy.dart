import 'firestore_utils.dart';

/// Тип зайнятості для вакансії.
enum EmploymentType {
  fullTime('Повна зайнятість'),
  partTime('Часткова зайнятість'),
  remote('Віддалено'),
  internship('Стажування');

  const EmploymentType(this.label);

  final String label;

  static EmploymentType fromName(String? name) =>
      EmploymentType.values.firstWhere((t) => t.name == name,
          orElse: () => EmploymentType.fullTime);
}

/// Вакансія, яку публікує роботодавець від імені своєї компанії.
class Vacancy {
  const Vacancy({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.ownerId,
    required this.title,
    required this.createdAt,
    this.city = '',
    this.salary = '',
    this.description = '',
    this.type = EmploymentType.fullTime,
    this.isOpen = true,
  });

  final String id;
  final String companyId;
  final String companyName;
  final String ownerId;
  final String title;
  final String city;
  final String salary;
  final String description;
  final EmploymentType type;
  final bool isOpen;
  final DateTime createdAt;

  Vacancy copyWith({
    String? companyName,
    String? title,
    String? city,
    String? salary,
    String? description,
    EmploymentType? type,
    bool? isOpen,
  }) {
    return Vacancy(
      id: id,
      companyId: companyId,
      ownerId: ownerId,
      createdAt: createdAt,
      companyName: companyName ?? this.companyName,
      title: title ?? this.title,
      city: city ?? this.city,
      salary: salary ?? this.salary,
      description: description ?? this.description,
      type: type ?? this.type,
      isOpen: isOpen ?? this.isOpen,
    );
  }

  Map<String, dynamic> toMap() => {
        'companyId': companyId,
        'companyName': companyName,
        'ownerId': ownerId,
        'title': title,
        'city': city,
        'salary': salary,
        'description': description,
        'type': type.name,
        'isOpen': isOpen,
        'createdAt': createdAt,
      };

  factory Vacancy.fromMap(String id, Map<String, dynamic> json) => Vacancy(
        id: id,
        companyId: json['companyId'] as String,
        companyName: json['companyName'] as String,
        ownerId: json['ownerId'] as String,
        title: json['title'] as String,
        city: json['city'] as String? ?? '',
        salary: json['salary'] as String? ?? '',
        description: json['description'] as String? ?? '',
        type: EmploymentType.fromName(json['type'] as String?),
        isOpen: json['isOpen'] as bool? ?? true,
        createdAt: readDate(json['createdAt']),
      );
}
