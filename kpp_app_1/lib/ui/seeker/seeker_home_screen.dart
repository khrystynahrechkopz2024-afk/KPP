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
import '../../logic/applications/applications_state.dart';
import '../../logic/interviews/interviews_cubit.dart';
import '../../logic/interviews/interviews_state.dart';
import '../../logic/profile/profile_cubit.dart';
import '../common/interview_details_screen.dart';
import '../common/shell_scaffold.dart';
import 'application_details_screen.dart';
import 'seeker_shell.dart';

/// Головна сторінка пошукача: показники, найближча співбесіда,
/// останні заявки.
class SeekerHomeScreen extends StatelessWidget {
  const SeekerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.select((ProfileCubit c) => c.state.profile);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ApplicationsCubit, ApplicationsState>(
          builder: (context, apps) {
            final recent = apps.visible.take(3).toList();
            return ListView(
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    StatCard(
                      icon: Icons.send_outlined,
                      value: apps.applications.length,
                      label: 'Заявок',
                      onTap: () => ShellScaffold.openTab(
                          context, SeekerShell.applicationsTab),
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      icon: Icons.event_outlined,
                      value: apps.countWhere(
                          (a) => a.stage == ApplicationStage.interview),
                      label: 'Співбесіди',
                      color: AppTheme.orangeText,
                      background: AppTheme.orangeBg,
                      onTap: () => ShellScaffold.openTab(
                          context, SeekerShell.interviewsTab),
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      icon: Icons.emoji_events_outlined,
                      value: apps.countWhere((a) =>
                          a.stage == ApplicationStage.offer ||
                          a.stage == ApplicationStage.hired),
                      label: 'Пропозиції',
                      color: AppTheme.successGreen,
                      background: AppTheme.successBg,
                    ),
                  ],
                ),
                const _NextInterview(),
                SectionHeader(
                  title: 'Останні заявки',
                  actionLabel: recent.isEmpty ? null : 'Усі',
                  onAction: () => ShellScaffold.openTab(
                      context, SeekerShell.applicationsTab),
                ),
                if (recent.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Ви ще не подали жодної заявки. Перегляньте '
                            'вакансії та відгукніться на цікаву.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => ShellScaffold.openTab(
                                context, SeekerShell.vacanciesTab),
                            child: const Text('Переглянути вакансії'),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final application in recent)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ApplicationCard(
                      application: application,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ApplicationDetailsScreen(
                            applicationId: application.id,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Найближча співбесіда (якщо є).
class _NextInterview extends StatelessWidget {
  const _NextInterview();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InterviewsCubit, InterviewsState>(
      builder: (context, state) {
        final upcoming = state.upcoming;
        if (upcoming.isEmpty) return const SizedBox.shrink();
        final next = upcoming.first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(title: 'Найближча співбесіда'),
            InterviewCard(
              interview: next,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InterviewDetailsScreen(interviewId: next.id),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
