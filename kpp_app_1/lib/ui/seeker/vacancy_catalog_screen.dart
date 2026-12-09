import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/widgets/vacancy_card.dart';
import '../../core/widgets/vacancy_filter_bar.dart';
import '../../data/models/vacancy.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/load_status.dart';
import '../../logic/vacancies/vacancies_cubit.dart';
import '../../logic/vacancies/vacancies_state.dart';
import '../common/vacancy_details_screen.dart';

/// Каталог відкритих вакансій із пошуком, фільтром і сортуванням.
class VacancyCatalogScreen extends StatelessWidget {
  const VacancyCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вакансії')),
      body: BlocBuilder<VacanciesCubit, VacanciesState>(
        builder: (context, state) {
          final cubit = context.read<VacanciesCubit>();
          if (state.status == LoadStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == LoadStatus.failure) {
            return ErrorState(
              message: state.message ?? '',
              onRetry: cubit.load,
            );
          }
          final visible = state.visible;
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
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _CatalogItem(vacancy: visible[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CatalogItem extends StatelessWidget {
  const _CatalogItem({required this.vacancy});

  final Vacancy vacancy;

  @override
  Widget build(BuildContext context) {
    final applied = context.select(
        (ApplicationsCubit c) => c.state.hasAppliedTo(vacancy.id));
    return VacancyCard(
      vacancy: vacancy,
      trailing: applied
          ? const StatusChip(
              label: 'Подано',
              background: AppTheme.blueSoft,
              foreground: AppTheme.primaryBlue,
            )
          : null,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VacancyDetailsScreen(vacancyId: vacancy.id),
        ),
      ),
    );
  }
}
