import '../../data/models/application_stage.dart';
import '../../data/models/job_application.dart';
import '../load_status.dart';

class ApplicationsState {
  const ApplicationsState({
    this.status = LoadStatus.loading,
    this.applications = const [],
    this.stageFilter,
    this.message,
  });

  final LoadStatus status;
  final List<JobApplication> applications;

  /// null — усі етапи.
  final ApplicationStage? stageFilter;
  final String? message;

  /// Відфільтрований список, найновіші зміни — вгорі.
  List<JobApplication> get visible {
    final result = applications
        .where((a) => stageFilter == null || a.stage == stageFilter)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return result;
  }

  int countWhere(bool Function(JobApplication) test) =>
      applications.where(test).length;

  bool hasAppliedTo(String vacancyId) =>
      applications.any((a) => a.vacancyId == vacancyId);

  JobApplication? byId(String id) {
    for (final a in applications) {
      if (a.id == id) return a;
    }
    return null;
  }

  ApplicationsState copyWith({
    LoadStatus? status,
    List<JobApplication>? applications,
    ApplicationStage? Function()? stageFilter,
    String? message,
  }) {
    return ApplicationsState(
      status: status ?? this.status,
      applications: applications ?? this.applications,
      stageFilter: stageFilter != null ? stageFilter() : this.stageFilter,
      message: message,
    );
  }
}
