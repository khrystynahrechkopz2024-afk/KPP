import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/media_picker.dart';
import '../../data/models/application_stage.dart';
import '../../data/models/job_application.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/user_role.dart';
import '../../data/models/vacancy.dart';
import '../../data/repositories/file_storage_repository.dart';
import '../../data/repositories/job_board_repository.dart';
import '../load_status.dart';
import '../safe_emit.dart';
import 'applications_state.dart';

/// Заявки: пошукач подає заявку з резюме, замінює резюме та відкликає
/// заявку; роботодавець переглядає заявки на свої вакансії й змінює етап.
class ApplicationsCubit extends Cubit<ApplicationsState>
    with SafeEmit<ApplicationsState> {
  ApplicationsCubit({
    required JobBoardRepository repository,
    required FileStorageRepository fileStorage,
    required UserProfile user,
  })  : _repo = repository,
        _files = fileStorage,
        _currentUser = user,
        super(const ApplicationsState()) {
    load();
  }

  final JobBoardRepository _repo;
  final FileStorageRepository _files;
  final UserProfile _currentUser;
  StreamSubscription<List<JobApplication>>? _subscription;

  /// Підписка на заявки з Firestore (повторний виклик — перепідключення).
  void load() {
    _subscription?.cancel();
    emit(state.copyWith(status: LoadStatus.loading));
    final stream = _currentUser.role == UserRole.employer
        ? _repo.watchApplicationsByEmployer(_currentUser.uid)
        : _repo.watchApplicationsBySeeker(_currentUser.uid);
    _subscription = stream.listen(
      (list) =>
          emit(state.copyWith(status: LoadStatus.loaded, applications: list)),
      onError: (_) => emit(state.copyWith(
        status: LoadStatus.failure,
        message: 'Не вдалося завантажити заявки',
      )),
    );
  }

  void filterByStage(ApplicationStage? stage) =>
      emit(state.copyWith(stageFilter: () => stage));

  /// Подання заявки: резюме завантажується у Firebase Storage,
  /// посилання на нього зберігається в документі заявки.
  Future<bool> apply({
    required Vacancy vacancy,
    required UserProfile profile,
    required PickedCv cv,
  }) async {
    if (state.hasAppliedTo(vacancy.id)) {
      emit(state.copyWith(message: 'Ви вже подали заявку на цю вакансію'));
      return false;
    }
    try {
      final stored = await _files.uploadCv(
        uid: profile.uid,
        file: cv.file,
        fileName: cv.name,
      );
      await _repo.saveApplication(JobApplication(
        id: _repo.newId(),
        vacancyId: vacancy.id,
        vacancyTitle: vacancy.title,
        companyName: vacancy.companyName,
        employerId: vacancy.ownerId,
        seekerId: profile.uid,
        seekerName: profile.name.isEmpty ? profile.email : profile.name,
        seekerEmail: profile.email,
        seekerPhone: profile.phone,
        cvName: stored.name,
        cvUrl: stored.url,
        cvPath: stored.path,
        history: [StageChange(ApplicationStage.submitted, DateTime.now())],
      ));
      return true;
    } catch (_) {
      emit(state.copyWith(
          message: 'Не вдалося подати заявку. Перевірте з\'єднання.'));
      return false;
    }
  }

  /// Заміна резюме (доступна, поки заявка на етапі «Подано»).
  Future<bool> replaceCv(JobApplication application, PickedCv cv) async {
    try {
      final stored = await _files.uploadCv(
        uid: application.seekerId,
        file: cv.file,
        fileName: cv.name,
      );
      await _repo.updateApplicationCv(application.copyWith(
        cvName: stored.name,
        cvUrl: stored.url,
        cvPath: stored.path,
      ));
      await _files.delete(application.cvPath);
      return true;
    } catch (_) {
      emit(state.copyWith(message: 'Не вдалося замінити резюме'));
      return false;
    }
  }

  /// Зміна етапу роботодавцем; зміна фіксується в історії.
  Future<bool> changeStage(
      JobApplication application, ApplicationStage stage) async {
    if (application.stage == stage) return true;
    try {
      await _repo.updateApplicationStage(application.copyWith(history: [
        ...application.history,
        StageChange(stage, DateTime.now()),
      ]));
      return true;
    } catch (_) {
      emit(state.copyWith(message: 'Не вдалося змінити етап'));
      return false;
    }
  }

  /// Відкликання заявки пошукачем: видаляються заявка, її співбесіди
  /// та файл резюме у сховищі.
  Future<bool> withdraw(JobApplication application) async {
    try {
      await _repo.deleteApplication(application);
      await _files.delete(application.cvPath);
      return true;
    } catch (_) {
      emit(state.copyWith(message: 'Не вдалося відкликати заявку'));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
