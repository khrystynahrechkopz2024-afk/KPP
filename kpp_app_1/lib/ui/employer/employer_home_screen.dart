import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/application_card.dart';
import '../../core/widgets/interview_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/application_stage.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/company/company_cubit.dart';
import '../../logic/company/company_state.dart';
import '../../logic/interviews/interviews_cubit.dart';
import '../../logic/load_status.dart';
import '../../logic/profile/profile_cubit.dart';
import '../../logic/vacancies/vacancies_cubit.dart';
import '../common/interview_details_screen.dart';
import '../common/shell_scaffold.dart';
import 'candidate_details_screen.dart';
import 'company_form_screen.dart';
import 'employer_shell.dart';

/// Головна сторінка роботодавця: компанія, показники, нові заявки,
/// найближчі співбесіди.
class EmployerHomeScreen extends StatelessWidget {
  const EmployerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.select((ProfileCubit c) => c.state.profile);
    final openVacancies = context.select((VacanciesCubit c) =>
        c.state.vacancies.where((v) => v.isOpen).length);
    final apps = context.watch<ApplicationsCubit>().state;
    final upcoming = context.watch<InterviewsCubit>().state.upcoming;
    final newApps = apps.visible
        .where((a) => a.stage == ApplicationStage.submitted)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                UserAvatar(
                  initials: profile.initials,
                  photoUrl: profile.photoUrl,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormatUa.today(DateTime.now()),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      Text(
                        'Привіт, ${profile.firstName}!',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _CompanyBanner(),
            const SizedBox(height: 16),
            Row(
              children: [
                StatCard(
                  icon: Icons.work_outline,
                  value: openVacancies,
                  label: 'Відкриті вакансії',
                  onTap: () =>
                      ShellScaffold.openTab(context, EmployerShell.vacanciesTab),
                ),
                const SizedBox(width: 12),
                StatCard(
                  icon: Icons.mark_email_unread_outlined,
                  value: newApps.length,
                  label: 'Нові заявки',
                  color: AppTheme.purpleText,
                  background: AppTheme.purpleBg,
                  onTap: () => ShellScaffold.openTab(
                      context, EmployerShell.candidatesTab),
                ),
                const SizedBox(width: 12),
                StatCard(
                  icon: Icons.event_outlined,
                  value: upcoming.length,
                  label: 'Співбесіди',
                  color: AppTheme.orangeText,
                  background: AppTheme.orangeBg,
                  onTap: () => ShellScaffold.openTab(
                      context, EmployerShell.interviewsTab),
                ),
              ],
            ),
            if (upcoming.isNotEmpty) ...[
              const SectionHeader(title: 'Найближча співбесіда'),
              InterviewCard(
                interview: upcoming.first,
                showCandidate: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        InterviewDetailsScreen(interviewId: upcoming.first.id),
                  ),
                ),
              ),
            ],
            SectionHeader(
              title: 'Нові заявки',
              actionLabel: newApps.isEmpty ? null : 'Усі кандидати',
              onAction: () =>
                  ShellScaffold.openTab(context, EmployerShell.candidatesTab),
            ),
            if (newApps.isEmpty)
              const Text(
                'Нових заявок немає. Вони з\'являться тут, щойно кандидати '
                'відгукнуться на ваші вакансії.',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            for (final application in newApps.take(3))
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
        ),
      ),
    );
  }
}

/// Нагадування створити компанію, якщо її ще немає.
class _CompanyBanner extends StatelessWidget {
  const _CompanyBanner();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompanyCubit, CompanyState>(
      builder: (context, state) {
        if (state.status != LoadStatus.loaded || state.company != null) {
          return const SizedBox.shrink();
        }
        return Card(
          color: AppTheme.blueSoft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Створіть профіль компанії',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Без нього не можна публікувати вакансії.',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CompanyFormScreen(),
                    ),
                  ),
                  child: const Text('Створити компанію'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
