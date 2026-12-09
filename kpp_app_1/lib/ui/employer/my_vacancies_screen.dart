import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/widgets/vacancy_card.dart';
import '../../core/widgets/vacancy_filter_bar.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/company/company_cubit.dart';
import '../../logic/load_status.dart';
import '../../logic/vacancies/vacancies_cubit.dart';
import '../../logic/vacancies/vacancies_state.dart';
import '../common/vacancy_details_screen.dart';
import 'company_form_screen.dart';
import 'vacancy_form_screen.dart';

/// Вакансії роботодавця з пошуком, фільтром і сортуванням.
class MyVacanciesScreen extends StatelessWidget {
  const MyVacanciesScreen({super.key});

  void _create(BuildContext context) {
    final hasCompany = context.read<CompanyCubit>().state.company != null;
    if (!hasCompany) {
      showMessage(context, 'Спочатку створіть профіль компанії');
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CompanyFormScreen()),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const VacancyFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мої вакансії')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('Вакансія'),
      ),
      body: BlocBuilder<VacanciesCubit, VacanciesState>(
        builder: (context, state) {
          final cubit = context.read<VacanciesCubit>();
          if (state.status == LoadStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == LoadStatus.failure) {
            return ErrorState(message: state.message ?? '', onRetry: cubit.load);
          }
          if (state.vacancies.isEmpty) {
            return const EmptyState(
              icon: Icons.work_outline,
              title: 'Вакансій ще немає',
              message: 'Натисніть «+ Вакансія», щоб опублікувати першу.',
            );
          }
          final visible = state.visible;
          final apps = context.watch<ApplicationsCubit>().state.applications;
          return Column(
            children: [
              VacancyFilterBar(state: state, cubit: cubit),
              Expanded(
                child: visible.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: 'Нічого не знайдено',
                        message: 'Змініть запит або фільтр.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final vacancy = visible[index];
                          final count = apps
                              .where((a) => a.vacancyId == vacancy.id)
                              .length;
                          return VacancyCard(
                            vacancy: vacancy,
                            trailing: StatusChip(
                              label: vacancy.isOpen
                                  ? 'Заявок: $count'
                                  : 'Закрита',
                              background: vacancy.isOpen
                                  ? AppTheme.blueSoft
                                  : AppTheme.greyBg,
                              foreground: vacancy.isOpen
                                  ? AppTheme.primaryBlue
                                  : AppTheme.greyText,
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VacancyDetailsScreen(
                                  vacancyId: vacancy.id,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
