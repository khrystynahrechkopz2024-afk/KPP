import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/cv_tile.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/interview_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/stage_timeline.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/application_stage.dart';
import '../../data/models/job_application.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/applications/applications_state.dart';
import '../../logic/interviews/interviews_cubit.dart';
import '../common/interview_details_screen.dart';
import 'apply_screen.dart';

/// Заявка пошукача: етап, історія, співбесіди, резюме лист.
class ApplicationDetailsScreen extends StatelessWidget {
  const ApplicationDetailsScreen({super.key, required this.applicationId});

  final String applicationId;

  Future<void> _withdraw(BuildContext context, JobApplication app) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Відкликати заявку?',
      message: 'Заявку на «${app.vacancyTitle}» та пов\'язані співбесіди '
          'буде видалено. Цю дію не можна скасувати.',
      confirmLabel: 'Відкликати',
    );
    if (!confirmed || !context.mounted) return;
    final cubit = context.read<ApplicationsCubit>();
    final ok = await cubit.withdraw(app);
    if (!context.mounted) return;
    if (ok) {
      showMessage(context, 'Заявку відкликано');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка', isError: true);
    }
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
              icon: Icons.description_outlined,
              title: 'Заявку не знайдено',
              message: 'Можливо, вакансію видалив роботодавець.',
            ),
          );
        }
        final canEdit = app.stage == ApplicationStage.submitted;
        final interviews = context.select(
            (InterviewsCubit c) => c.state.forApplication(app.id));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Заявка'),
            actions: [
              if (canEdit)
                IconButton(
                  tooltip: 'Замінити резюме',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ApplyScreen(existing: app),
                    ),
                  ),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.vacancyTitle,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        app.companyName,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      StatusChip(
                        label: app.stage.label,
                        background: app.stage.background,
                        foreground: app.stage.foreground,
                      ),
                    ],
                  ),
                ),
              ),
              if (interviews.isNotEmpty) ...[
                const SectionHeader(title: 'Співбесіди'),
                for (final interview in interviews)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InterviewCard(
                      interview: interview,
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
              ],
              const SectionHeader(title: 'Історія розгляду'),
              StageTimeline(history: app.history),
              const SectionHeader(title: 'Резюме'),
              CvTile.stored(name: app.cvName, storagePath: app.cvPath),
              const SizedBox(height: 32),
              if (!app.stage.isFinal)
                OutlinedButton(
                  onPressed: () => _withdraw(context, app),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorRed,
                    side: const BorderSide(color: AppTheme.errorRed),
                  ),
                  child: const Text('Відкликати заявку'),
                ),
            ],
          ),
        );
      },
    );
  }
}
