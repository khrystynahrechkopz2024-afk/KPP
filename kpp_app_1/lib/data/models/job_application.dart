import 'application_stage.dart';
import 'firestore_utils.dart';

/// Запис в історії зміни етапів заявки.
class StageChange {
  const StageChange(this.stage, this.date);

  final ApplicationStage stage;
  final DateTime date;

  Map<String, dynamic> toMap() => {'stage': stage.name, 'date': date};

  factory StageChange.fromMap(Map<String, dynamic> json) => StageChange(
        ApplicationStage.fromName(json['stage'] as String?),
        readDate(json['date']),
      );
}

/// Заявка пошукача на вакансію.
///
/// Назва вакансії, компанії та контакти кандидата дублюються в документі
/// (денормалізація), щоб списки відображалися одним запитом до Firestore.
class JobApplication {
  const JobApplication({
    required this.id,
    required this.vacancyId,
    required this.vacancyTitle,
    required this.companyName,
    required this.employerId,
    required this.seekerId,
    required this.seekerName,
    required this.seekerEmail,
    required this.history,
    this.seekerPhone = '',
    this.cvName = '',
    this.cvUrl = '',
    this.cvPath = '',
  });

  final String id;
  final String vacancyId;
  final String vacancyTitle;
  final String companyName;
  final String employerId;
  final String seekerId;
  final String seekerName;
  final String seekerEmail;
  final String seekerPhone;

  /// Ім'я файлу резюме, яке бачить користувач (наприклад, CV_Koval.pdf).
  final String cvName;

  /// Посилання для завантаження файлу з Firebase Storage.
  final String cvUrl;

  /// Шлях до файлу в Firebase Storage (`cvs/{uid}/{файл}`).
  final String cvPath;

  /// Історія етапів; останній запис — поточний етап.
  final List<StageChange> history;

  bool get hasCv => cvPath.isNotEmpty;
  ApplicationStage get stage => history.last.stage;
  DateTime get createdAt => history.first.date;
  DateTime get updatedAt => history.last.date;

  JobApplication copyWith({
    String? cvName,
    String? cvUrl,
    String? cvPath,
    List<StageChange>? history,
  }) {
    return JobApplication(
      id: id,
      vacancyId: vacancyId,
      vacancyTitle: vacancyTitle,
      companyName: companyName,
      employerId: employerId,
      seekerId: seekerId,
      seekerName: seekerName,
      seekerEmail: seekerEmail,
      seekerPhone: seekerPhone,
      cvName: cvName ?? this.cvName,
      cvUrl: cvUrl ?? this.cvUrl,
      cvPath: cvPath ?? this.cvPath,
      history: history ?? this.history,
    );
  }

  Map<String, dynamic> toMap() => {
        'vacancyId': vacancyId,
        'vacancyTitle': vacancyTitle,
        'companyName': companyName,
        'employerId': employerId,
        'seekerId': seekerId,
        'seekerName': seekerName,
        'seekerEmail': seekerEmail,
        'seekerPhone': seekerPhone,
        'cvName': cvName,
        'cvUrl': cvUrl,
        'cvPath': cvPath,
        'stage': stage.name,
        'updatedAt': updatedAt,
        'history': history.map((h) => h.toMap()).toList(),
      };

  factory JobApplication.fromMap(String id, Map<String, dynamic> json) =>
      JobApplication(
        id: id,
        vacancyId: json['vacancyId'] as String,
        vacancyTitle: json['vacancyTitle'] as String,
        companyName: json['companyName'] as String,
        employerId: json['employerId'] as String,
        seekerId: json['seekerId'] as String,
        seekerName: json['seekerName'] as String,
        seekerEmail: json['seekerEmail'] as String,
        seekerPhone: json['seekerPhone'] as String? ?? '',
        cvName: json['cvName'] as String? ?? '',
        cvUrl: json['cvUrl'] as String? ?? '',
        cvPath: json['cvPath'] as String? ?? '',
        history: (json['history'] as List<dynamic>)
            .map((h) => StageChange.fromMap(Map<String, dynamic>.from(h as Map)))
            .toList(),
      );
}
