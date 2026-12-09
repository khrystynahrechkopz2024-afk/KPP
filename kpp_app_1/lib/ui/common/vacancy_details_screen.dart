import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/application_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_tile.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/user_role.dart';
import '../../data/models/vacancy.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/applications/applications_state.dart';
import '../../logic/profile/profile_cubit.dart';
import '../../logic/vacancies/vacancies_cubit.dart';
import '../../logic/vacancies/vacancies_state.dart';
import '../employer/candidate_details_screen.dart';
import '../employer/vacancy_form_screen.dart';
import '../seeker/application_details_screen.dart';
import '../seeker/apply_screen.dart';

/// Перегляд вакансії. Пошукач може подати заявку,
/// роботодавець — редагувати вакансію та переглянути кандидатів.
class VacancyDetailsScreen extends StatelessWidget {
  const VacancyDetailsScreen({super.key, required this.vacancyId});

  final String vacancyId;

  Vacancy? _find(VacanciesState state) {
    for (final v in state.vacancies) {
      if (v.id == vacancyId) return v;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isEmployer = context.select(
        (ProfileCubit c) => c.state.profile.role == UserRole.employer);

    return BlocBuilder<VacanciesCubit, VacanciesState>(
      builder: (context, state) {
        final vacancy = _find(state);
        if (vacancy == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.work_off_outlined,
              title: 'Вакансію не знайдено',
              message: 'Можливо, її видалили або закрили.',
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Вакансія'),
            actions: [
              if (isEmployer)
                IconButton(
                  tooltip: 'Редагувати',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VacancyFormScreen(existing: vacancy),
                    ),
                  ),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _VacancyInfo(vacancy: vacancy, showStatus: isEmployer),
              if (isEmployer) _Candidates(vacancyId: vacancy.id),
            ],
          ),
          bottomNavigationBar:
              isEmployer ? null : _ApplyBar(vacancy: vacancy),
        );
      },
    );
  }
}

class _VacancyInfo extends StatelessWidget {
  const _VacancyInfo({required this.vacancy, required this.showStatus});

  final Vacancy vacancy;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              vacancy.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              vacancy.companyName,
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.primaryBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (showStatus) ...[
              const SizedBox(height: 12),
              StatusChip(
                label: vacancy.isOpen ? 'Відкрита' : 'Закрита',
                background:
                    vacancy.isOpen ? AppTheme.successBg : AppTheme.greyBg,
                foreground:
                    vacancy.isOpen ? AppTheme.successGreen : AppTheme.greyText,
              ),
            ],
            const Divider(height: 28),
            InfoTile(
              icon: Icons.schedule_outlined,
              label: 'Тип зайнятості',
              value: vacancy.type.label,
            ),
            InfoTile(
              icon: Icons.location_on_outlined,
              label: 'Місто',
              value: vacancy.city,
            ),
            InfoTile(
              icon: Icons.payments_outlined,
              label: 'Заробітна плата',
              value: vacancy.salary,
            ),
            InfoTile(
              icon: Icons.event_outlined,
              label: 'Опубліковано',
              value: DateFormatUa.date(vacancy.createdAt),
            ),
            if (vacancy.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Опис',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(vacancy.description, style: const TextStyle(height: 1.4)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Кандидати на вакансію (для роботодавця).
class _Candidates extends StatelessWidget {
  const _Candidates({required this.vacancyId});

  final String vacancyId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ApplicationsCubit, ApplicationsState>(
      builder: (context, state) {
        final list = state.visible
            .where((a) => a.vacancyId == vacancyId)
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: 'Кандидати (${list.length})'),
            if (list.isEmpty)
              const Text(
                'На цю вакансію ще ніхто не відгукнувся.',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            for (final application in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ApplicationCard(
                  application: application,
                  showCandidate: true,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CandidateDetailsScreen(
                        applicationId: application.id,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Нижня панель з дією для пошукача.
class _ApplyBar extends StatelessWidget {
  const _ApplyBar({required this.vacancy});

  final Vacancy vacancy;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: BlocBuilder<ApplicationsCubit, ApplicationsState>(
          builder: (context, state) {
            final application = state.applications
                .where((a) => a.vacancyId == vacancy.id)
                .firstOrNull;
            if (application != null) {
              return OutlinedButton.icon(
                icon: const Icon(Icons.check_circle_outline),
                label: Text('Заявку подано · ${application.stage.label}'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ApplicationDetailsScreen(
                      applicationId: application.id,
                    ),
                  ),
                ),
              );
            }
            return ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ApplyScreen(vacancy: vacancy)),
              ),
              child: const Text('Подати заявку'),
            );
          },
        ),
      ),
    );
  }
}
