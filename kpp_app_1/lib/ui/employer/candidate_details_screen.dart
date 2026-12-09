import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/cv_tile.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_tile.dart';
import '../../core/widgets/interview_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/stage_timeline.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/application_stage.dart';
import '../../data/models/job_application.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/applications/applications_state.dart';
import '../../logic/interviews/interviews_cubit.dart';
import '../common/interview_details_screen.dart';
import 'interview_form_screen.dart';

/// Заявка кандидата з боку роботодавця: контакти, зміна етапу,
/// призначення співбесід.
class CandidateDetailsScreen extends StatelessWidget {
  const CandidateDetailsScreen({super.key, required this.applicationId});

  final String applicationId;

  Future<void> _changeStage(BuildContext context, JobApplication app) async {
    final stage = await showModalBottomSheet<ApplicationStage>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Етап розгляду',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            for (final s in ApplicationStage.values)
              ListTile(
                leading: Icon(
                  s == app.stage
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: s.foreground,
                ),
                title: Text(s.label),
                onTap: () => Navigator.pop(context, s),
              ),
          ],
        ),
      ),
    );
    if (stage == null || !context.mounted) return;
    final cubit = context.read<ApplicationsCubit>();
    final ok = await cubit.changeStage(app, stage);
    if (!context.mounted) return;
    showMessage(
      context,
      ok ? 'Етап змінено на «${stage.label}»' : cubit.state.message ?? 'Помилка',
      isError: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ApplicationsCubit, ApplicationsState>(
      builder: (context, state) {
        final app = state.byId(applicationId);
        if (app == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.person_off_outlined,
              title: 'Заявку не знайдено',
              message: 'Можливо, кандидат відкликав її.',
            ),
          );
        }
        final interviews = context.select(
            (InterviewsCubit c) => c.state.forApplication(app.id));

        return Scaffold(
          appBar: AppBar(title: const Text('Кандидат')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          UserAvatar(
                            initials: app.seekerName.isEmpty
                                ? '?'
                                : app.seekerName[0].toUpperCase(),
                            size: 56,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  app.seekerName,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryDark,
                                  ),
                                ),
                                Text(
                                  app.vacancyTitle,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      InfoTile(
                        icon: Icons.mail_outline,
                        label: 'Email',
                        value: app.seekerEmail,
                      ),
                      InfoTile(
                        icon: Icons.phone_outlined,
                        label: 'Телефон',
                        value: app.seekerPhone,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          StatusChip(
                            label: app.stage.label,
                            background: app.stage.background,
                            foreground: app.stage.foreground,
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => _changeStage(context, app),
                            icon: const Icon(Icons.swap_vert),
                            label: const Text('Змінити етап'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SectionHeader(title: 'Резюме'),
              CvTile.stored(name: app.cvName, storagePath: app.cvPath),
              const SectionHeader(title: 'Співбесіди'),
              if (interviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Співбесід ще не призначено.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              for (final interview in interviews)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InterviewCard(
                    interview: interview,
                    showCandidate: true,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InterviewDetailsScreen(
                          interviewId: interview.id,
                        ),
                      ),
                    ),
                  ),
                ),
              if (!app.stage.isFinal)
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InterviewFormScreen(application: app),
                    ),
                  ),
                  icon: const Icon(Icons.event_available_outlined),
                  label: const Text('Призначити співбесіду'),
                ),
              const SectionHeader(title: 'Історія розгляду'),
              StageTimeline(history: app.history),
            ],
          ),
        );
      },
    );
  }
}
