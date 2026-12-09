import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/company.dart';
import '../../data/repositories/job_board_repository.dart';
import '../load_status.dart';
import '../safe_emit.dart';
import 'company_state.dart';

/// Компанія роботодавця: створення, редагування та видалення.
/// Дані надходять із Firestore потоком і оновлюються автоматично.
class CompanyCubit extends Cubit<CompanyState> with SafeEmit<CompanyState> {
  CompanyCubit({
    required JobBoardRepository repository,
    required String ownerId,
  })  : _repo = repository,
        _owner = ownerId,
        super(const CompanyState()) {
    load();
  }

  final JobBoardRepository _repo;
  final String _owner;
  StreamSubscription<Company?>? _subscription;

  /// Підписка на документ компанії (повторний виклик — перепідключення).
  void load() {
    _subscription?.cancel();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscription = _repo.watchCompany(_owner).listen(
          (company) => emit(
              state.copyWith(status: LoadStatus.loaded, company: () => company)),
          onError: (_) => emit(state.copyWith(
            status: LoadStatus.failure,
            message: 'Не вдалося завантажити дані компанії',
          )),
        );
  }

  Future<bool> save({
    required String name,
    required String city,
    required String website,
    required String email,
    required String description,
  }) async {
    emit(state.copyWith(isSaving: true));
    try {
      final existing = state.company;
      final company = existing == null
          ? Company(
              id: _owner,
              ownerId: _owner,
              name: name.trim(),
              city: city.trim(),
              website: website.trim(),
              email: email.trim(),
              description: description.trim(),
            )
          : existing.copyWith(
              name: name.trim(),
              city: city.trim(),
              website: website.trim(),
              email: email.trim(),
              description: description.trim(),
            );
      await _repo.saveCompany(company);
      emit(state.copyWith(isSaving: false));
      return true;
    } catch (_) {
      emit(state.copyWith(
          isSaving: false, message: 'Не вдалося зберегти компанію'));
      return false;
    }
  }

  Future<bool> delete() async {
    if (state.company == null) return false;
    emit(state.copyWith(isSaving: true));
    try {
      await _repo.deleteCompany(_owner);
      emit(state.copyWith(isSaving: false));
      return true;
    } catch (_) {
      emit(state.copyWith(
          isSaving: false, message: 'Не вдалося видалити компанію'));
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
