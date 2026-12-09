import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/company.dart';
import '../../data/models/user_profile.dart';
import '../../data/models/user_role.dart';
import '../../data/models/vacancy.dart';
import '../../data/repositories/job_board_repository.dart';
import '../load_status.dart';
import '../safe_emit.dart';
import 'vacancies_state.dart';

/// Вакансії: для пошукача — каталог відкритих вакансій,
/// для роботодавця — власні вакансії з CRUD-операціями.
class VacanciesCubit extends Cubit<VacanciesState> with SafeEmit<VacanciesState> {
  VacanciesCubit({
    required JobBoardRepository repository,
    required UserProfile user,
  })  : _repo = repository,
        _currentUser = user,
        super(const VacanciesState()) {
    load();
  }

  final JobBoardRepository _repo;
  final UserProfile _currentUser;
  StreamSubscription<List<Vacancy>>? _subscription;

  bool get _isEmployer => _currentUser.role == UserRole.employer;

  /// Підписка на вакансії з Firestore (повторний виклик — перепідключення).
  void load() {
    _subscription?.cancel();
    emit(state.copyWith(status: LoadStatus.loading));
    final stream = _isEmployer
        ? _repo.watchVacanciesByOwner(_currentUser.uid)
        : _repo.watchOpenVacancies();
    _subscription = stream.listen(
      (list) => emit(state.copyWith(status: LoadStatus.loaded, vacancies: list)),
      onError: (_) => emit(state.copyWith(
        status: LoadStatus.failure,
        message: 'Не вдалося завантажити вакансії',
      )),
    );
  }

  void search(String query) => emit(state.copyWith(query: query));

  void filterByType(EmploymentType? type) =>
      emit(state.copyWith(typeFilter: () => type));

  void toggleSort() => emit(state.copyWith(newestFirst: !state.newestFirst));

  /// Створює нову вакансію (existing == null) або оновлює наявну.
  Future<bool> save({
    required Company company,
    Vacancy? existing,
    required String title,
    required String city,
    required String salary,
    required String description,
    required EmploymentType type,
    required bool isOpen,
  }) async {
    try {
      final vacancy = existing == null
          ? Vacancy(
              id: _repo.newId(),
              companyId: company.id,
              companyName: company.name,
              ownerId: _currentUser.uid,
              title: title.trim(),
              city: city.trim(),
              salary: salary.trim(),
              description: description.trim(),
              type: type,
              isOpen: isOpen,
              createdAt: DateTime.now(),
            )
          : existing.copyWith(
              title: title.trim(),
              city: city.trim(),
              salary: salary.trim(),
              description: description.trim(),
              type: type,
              isOpen: isOpen,
            );
      await _repo.saveVacancy(vacancy);
      return true;
    } catch (_) {
      emit(state.copyWith(message: 'Не вдалося зберегти вакансію'));
      return false;
    }
  }

  Future<bool> delete(Vacancy vacancy) async {
    try {
      await _repo.deleteVacancy(vacancy);
      return true;
    } catch (_) {
      emit(state.copyWith(message: 'Не вдалося видалити вакансію'));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
