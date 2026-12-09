import '../../data/models/company.dart';
import '../load_status.dart';

class CompanyState {
  const CompanyState({
    this.status = LoadStatus.loading,
    this.company,
    this.isSaving = false,
    this.message,
  });

  final LoadStatus status;

  /// null — компанію ще не створено.
  final Company? company;
  final bool isSaving;
  final String? message;

  CompanyState copyWith({
    LoadStatus? status,
    Company? Function()? company,
    bool? isSaving,
    String? message,
  }) {
    return CompanyState(
      status: status ?? this.status,
      company: company != null ? company() : this.company,
      isSaving: isSaving ?? this.isSaving,
      message: message,
    );
  }
}
