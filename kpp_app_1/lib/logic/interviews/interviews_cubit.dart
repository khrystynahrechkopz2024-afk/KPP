import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/application_stage.dart';
import '../../data/models/interview.dart';
import '../../data/models/job_application.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/job_board_repository.dart';
import '../load_status.dart';
import '../safe_emit.dart';
import 'interviews_state.dart';

/// Співбесіди: роботодавець призначає, змінює та скасовує їх,
/// пошукач підтверджує або відхиляє запрошення.
class InterviewsCubit extends Cubit<InterviewsState> with SafeEmit<InterviewsState> {
  InterviewsCubit({
    required JobBoardRepository repository,
    required UserProfile user,
  })  : _repo = repository,
        _currentUser = user,
        super(const InterviewsState()) {
    load();
  }

  final JobBoardRepository _repo;
  final UserProfile _currentUser;
  StreamSubscription<List<Interview>>? _subscription;

  /// Підписка на співбесіди з Firestore (повторний виклик — перепідключення).
  void load() {
    _subscription?.cancel();
    emit(state.copyWith(status: LoadStatus.loading));
    final stream = _currentUser.role == UserRole.employer
        ? _repo.watchInterviewsByEmployer(_currentUser.uid)
        : _repo.watchInterviewsBySeeker(_currentUser.uid);
    _subscription = stream.listen(
      (list) =>
          emit(state.copyWith(status: LoadStatus.loaded, interviews: list)),
      onError: (_) => emit(state.copyWith(
        status: LoadStatus.failure,
        message: 'Не вдалося завантажити співбесіди',
      )),
    );
  }

  /// Призначає нову співбесіду або оновлює наявну.
  /// Під час призначення заявка переходить на етап «Співбесіда».
  Future<bool> save({
    required JobApplication application,
    Interview? existing,
    required DateTime start,
    required int durationMinutes,
    required InterviewFormat format,
    required String location,
    required String notes,
  }) async {
    try {
      if (existing == null) {
        await _repo.saveInterview(Interview(
          id: _repo.newId(),
          applicationId: application.id,
          employerId: application.employerId,
          seekerId: application.seekerId,
          vacancyTitle: application.vacancyTitle,
          companyName: application.companyName,
          seekerName: application.seekerName,
          start: start,
          durationMinutes: durationMinutes,
          format: format,
          location: location.trim(),
          notes: notes.trim(),
        ));
        if (application.stage != ApplicationStage.interview &&
            !application.stage.isFinal) {
          await _repo.updateApplicationStage(application.copyWith(history: [
            ...application.history,
            StageChange(ApplicationStage.interview, DateTime.now()),
          ]));
        }
      } else {
        // Після зміни часу кандидат має підтвердити участь повторно.
        final timeChanged = existing.start != start ||
            existing.durationMinutes != durationMinutes;
        await _repo.saveInterview(existing.copyWith(
          start: start,
          durationMinutes: durationMinutes,
          format: format,
          location: location.trim(),
          notes: notes.trim(),
          response: timeChanged ? InterviewResponse.pending : null,
        ));
      }
      return true;
    } catch (_) {
      emit(state.copyWith(message: 'Не вдалося зберегти співбесіду'));
      return false;
    }
  }

  Future<bool> respond(Interview interview, InterviewResponse response) async {
    try {
      await _repo.updateInterviewResponse(
          interview.copyWith(response: response));
      return true;
    } catch (_) {
      emit(state.copyWith(message: 'Не вдалося надіслати відповідь'));
      return false;
    }
  }

  Future<bool> delete(String interviewId) async {
    try {
      await _repo.deleteInterview(interviewId);
      return true;
    } catch (_) {
      emit(state.copyWith(message: 'Не вдалося скасувати співбесіду'));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
