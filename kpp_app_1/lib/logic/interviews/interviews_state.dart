import '../../data/models/interview.dart';
import '../load_status.dart';

class InterviewsState {
  const InterviewsState({
    this.status = LoadStatus.loading,
    this.interviews = const [],
    this.message,
  });

  final LoadStatus status;
  final List<Interview> interviews;
  final String? message;

  /// Майбутні співбесіди — від найближчої.
  List<Interview> get upcoming =>
      interviews.where((i) => i.isUpcoming).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  /// Минулі співбесіди — від найновішої.
  List<Interview> get past => interviews.where((i) => !i.isUpcoming).toList()
    ..sort((a, b) => b.start.compareTo(a.start));

  List<Interview> forApplication(String applicationId) =>
      interviews.where((i) => i.applicationId == applicationId).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  Interview? byId(String id) {
    for (final i in interviews) {
      if (i.id == id) return i;
    }
    return null;
  }

  InterviewsState copyWith({
    LoadStatus? status,
    List<Interview>? interviews,
    String? message,
  }) {
    return InterviewsState(
      status: status ?? this.status,
      interviews: interviews ?? this.interviews,
      message: message,
    );
  }
}
