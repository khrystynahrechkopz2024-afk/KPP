import '../../data/models/vacancy.dart';
import '../load_status.dart';

class VacanciesState {
  const VacanciesState({
    this.status = LoadStatus.loading,
    this.vacancies = const [],
    this.query = '',
    this.typeFilter,
    this.newestFirst = true,
    this.message,
  });

  final LoadStatus status;
  final List<Vacancy> vacancies;
  final String query;

  /// null — усі типи зайнятості.
  final EmploymentType? typeFilter;
  final bool newestFirst;
  final String? message;

  /// Список з урахуванням пошуку, фільтра та сортування.
  List<Vacancy> get visible {
    final q = query.trim().toLowerCase();
    final result = vacancies.where((v) {
      final matchesQuery = q.isEmpty ||
          v.title.toLowerCase().contains(q) ||
          v.companyName.toLowerCase().contains(q) ||
          v.city.toLowerCase().contains(q);
      final matchesType = typeFilter == null || v.type == typeFilter;
      return matchesQuery && matchesType;
    }).toList();
    result.sort((a, b) => newestFirst
        ? b.createdAt.compareTo(a.createdAt)
        : a.createdAt.compareTo(b.createdAt));
    return result;
  }

  VacanciesState copyWith({
    LoadStatus? status,
    List<Vacancy>? vacancies,
    String? query,
    EmploymentType? Function()? typeFilter,
    bool? newestFirst,
    String? message,
  }) {
    return VacanciesState(
      status: status ?? this.status,
      vacancies: vacancies ?? this.vacancies,
      query: query ?? this.query,
      typeFilter: typeFilter != null ? typeFilter() : this.typeFilter,
      newestFirst: newestFirst ?? this.newestFirst,
      message: message,
    );
  }
}
