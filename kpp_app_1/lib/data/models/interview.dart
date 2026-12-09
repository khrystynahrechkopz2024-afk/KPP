import 'firestore_utils.dart';

/// Формат проведення співбесіди.
enum InterviewFormat {
  online('Онлайн'),
  office('В офісі'),
  phone('Телефоном');

  const InterviewFormat(this.label);

  final String label;

  static InterviewFormat fromName(String? name) =>
      InterviewFormat.values.firstWhere((f) => f.name == name,
          orElse: () => InterviewFormat.online);
}

/// Відповідь кандидата на запрошення.
enum InterviewResponse {
  pending('Очікує відповіді'),
  confirmed('Підтверджено'),
  declined('Відхилено кандидатом');

  const InterviewResponse(this.label);

  final String label;

  static InterviewResponse fromName(String? name) =>
      InterviewResponse.values.firstWhere((r) => r.name == name,
          orElse: () => InterviewResponse.pending);
}

/// Співбесіда, яку роботодавець призначає за заявкою кандидата.
class Interview {
  const Interview({
    required this.id,
    required this.applicationId,
    required this.employerId,
    required this.seekerId,
    required this.vacancyTitle,
    required this.companyName,
    required this.seekerName,
    required this.start,
    required this.durationMinutes,
    this.format = InterviewFormat.online,
    this.location = '',
    this.notes = '',
    this.response = InterviewResponse.pending,
  });

  final String id;
  final String applicationId;
  final String employerId;
  final String seekerId;
  final String vacancyTitle;
  final String companyName;
  final String seekerName;
  final DateTime start;
  final int durationMinutes;
  final InterviewFormat format;

  /// Посилання на відеозустріч, адреса або номер телефону — залежно від формату.
  final String location;
  final String notes;
  final InterviewResponse response;

  DateTime get end => start.add(Duration(minutes: durationMinutes));
  bool get isUpcoming => end.isAfter(DateTime.now());

  Interview copyWith({
    DateTime? start,
    int? durationMinutes,
    InterviewFormat? format,
    String? location,
    String? notes,
    InterviewResponse? response,
  }) {
    return Interview(
      id: id,
      applicationId: applicationId,
      employerId: employerId,
      seekerId: seekerId,
      vacancyTitle: vacancyTitle,
      companyName: companyName,
      seekerName: seekerName,
      start: start ?? this.start,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      format: format ?? this.format,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      response: response ?? this.response,
    );
  }

  Map<String, dynamic> toMap() => {
        'applicationId': applicationId,
        'employerId': employerId,
        'seekerId': seekerId,
        'vacancyTitle': vacancyTitle,
        'companyName': companyName,
        'seekerName': seekerName,
        'start': start,
        'durationMinutes': durationMinutes,
        'format': format.name,
        'location': location,
        'notes': notes,
        'response': response.name,
      };

  factory Interview.fromMap(String id, Map<String, dynamic> json) =>
      Interview(
        id: id,
        applicationId: json['applicationId'] as String,
        employerId: json['employerId'] as String,
        seekerId: json['seekerId'] as String,
        vacancyTitle: json['vacancyTitle'] as String,
        companyName: json['companyName'] as String,
        seekerName: json['seekerName'] as String,
        start: readDate(json['start']),
        durationMinutes: (json['durationMinutes'] as num).toInt(),
        format: InterviewFormat.fromName(json['format'] as String?),
        location: json['location'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        response: InterviewResponse.fromName(json['response'] as String?),
      );
}
