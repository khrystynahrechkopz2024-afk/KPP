import 'package:flutter/material.dart';

import '../../data/models/vacancy.dart';
import '../../logic/vacancies/vacancies_cubit.dart';
import '../../logic/vacancies/vacancies_state.dart';
import '../theme/app_theme.dart';

/// Поле пошуку, фільтр типу зайнятості та сортування за датою.
/// Використовується і пошукачем, і роботодавцем.
class VacancyFilterBar extends StatelessWidget {
  const VacancyFilterBar({super.key, required this.state, required this.cubit});

  final VacanciesState state;
  final VacanciesCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            onChanged: cubit.search,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Посада, компанія або місто',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Усі'),
                  selected: state.typeFilter == null,
                  onSelected: (_) => cubit.filterByType(null),
                ),
              ),
              for (final type in EmploymentType.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type.label),
                    selected: state.typeFilter == type,
                    onSelected: (_) => cubit.filterByType(type),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Знайдено: ${state.visible.length}',
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
              ),
              TextButton.icon(
                onPressed: cubit.toggleSort,
                icon: Icon(state.newestFirst
                    ? Icons.arrow_downward
                    : Icons.arrow_upward),
                label: Text(state.newestFirst ? 'Спершу нові' : 'Спершу старі'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
