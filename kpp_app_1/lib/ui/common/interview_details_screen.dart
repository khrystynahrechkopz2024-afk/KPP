import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_tile.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/interview.dart';
import '../../data/models/user_role.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/interviews/interviews_cubit.dart';
import '../../logic/interviews/interviews_state.dart';
import '../../logic/profile/profile_cubit.dart';
import '../employer/interview_form_screen.dart';

/// Перегляд співбесіди. Пошукач підтверджує або відхиляє запрошення,
/// роботодавець редагує або скасовує співбесіду.
class InterviewDetailsScreen extends StatelessWidget {
  const InterviewDetailsScreen({super.key, required this.interviewId});

  final String interviewId;

  String _locationLabel(InterviewFormat format) => switch (format) {
        InterviewFormat.online => 'Посилання на зустріч',
        InterviewFormat.office => 'Адреса',
        InterviewFormat.phone => 'Номер телефону',
      };

  Future<void> _respond(BuildContext context, Interview interview,
      InterviewResponse response) async {
    final cubit = context.read<InterviewsCubit>();
    final ok = await cubit.respond(interview, response);
    if (!context.mounted) return;
    showMessage(
      context,
      ok
          ? (response == InterviewResponse.confirmed
              ? 'Участь підтверджено'
              : 'Запрошення відхилено')
          : cubit.state.message ?? 'Помилка',
      isError: !ok,
    );
  }

  Future<void> _cancel(BuildContext context, Interview interview) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Скасувати співбесіду?',
      message: 'Співбесіду з ${interview.seekerName} буде видалено.',
      confirmLabel: 'Скасувати співбесіду',
    );
    if (!confirmed || !context.mounted) return;
    final cubit = context.read<InterviewsCubit>();
    final ok = await cubit.delete(interview.id);
    if (!context.mounted) return;
    if (ok) {
      showMessage(context, 'Співбесіду скасовано');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка', isError: true);
    }
  }

  void _edit(BuildContext context, Interview interview) {
    final application =
        context.read<ApplicationsCubit>().state.byId(interview.applicationId);
    if (application == null) {
      showMessage(context, 'Заявку кандидата не знайдено', isError: true);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InterviewFormScreen(
          application: application,
          existing: interview,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEmployer = context.select(
        (ProfileCubit c) => c.state.profile.role == UserRole.employer);

    return BlocBuilder<InterviewsCubit, InterviewsState>(
      builder: (context, state) {
        final interview = state.byId(interviewId);
        if (interview == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.event_busy_outlined,
              title: 'Співбесіду не знайдено',
              message: 'Можливо, її скасували.',
            ),
          );
        }

        final response = interview.response;
        final responseColor = switch (response) {
          InterviewResponse.confirmed => AppTheme.successGreen,
          InterviewResponse.declined => AppTheme.errorRed,
          InterviewResponse.pending => AppTheme.orangeText,
        };
        final responseBg = switch (response) {
          InterviewResponse.confirmed => AppTheme.successBg,
          InterviewResponse.declined => AppTheme.errorBg,
          InterviewResponse.pending => AppTheme.orangeBg,
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text('Співбесіда'),
            actions: [
              if (isEmployer && interview.isUpcoming)
                IconButton(
                  tooltip: 'Редагувати',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(context, interview),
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
                        interview.vacancyTitle,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isEmployer
                            ? interview.seekerName
                            : interview.companyName,
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      StatusChip(
                        label: interview.isUpcoming
                            ? response.label
                            : 'Завершено',
                        background:
                            interview.isUpcoming ? responseBg : AppTheme.greyBg,
                        foreground: interview.isUpcoming
                            ? responseColor
                            : AppTheme.greyText,
                      ),
                      const Divider(height: 28),
                      InfoTile(
                        icon: Icons.event_outlined,
                        label: 'Дата',
                        value: DateFormatUa.date(interview.start),
                      ),
                      InfoTile(
                        icon: Icons.schedule_outlined,
                        label: 'Час',
                        value: '${DateFormatUa.time(interview.start)} – '
                            '${DateFormatUa.time(interview.end)}',
                      ),
                      InfoTile(
                        icon: Icons.videocam_outlined,
                        label: 'Формат',
                        value: interview.format.label,
                      ),
                      InfoTile(
                        icon: Icons.place_outlined,
                        label: _locationLabel(interview.format),
                        value: interview.location,
                      ),
                      InfoTile(
                        icon: Icons.notes_outlined,
                        label: 'Примітки',
                        value: interview.notes,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: !interview.isUpcoming
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: isEmployer
                        ? OutlinedButton(
                            onPressed: () => _cancel(context, interview),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.errorRed,
                              side: const BorderSide(color: AppTheme.errorRed),
                            ),
                            child: const Text('Скасувати співбесіду'),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: response ==
                                          InterviewResponse.declined
                                      ? null
                                      : () => _respond(context, interview,
                                          InterviewResponse.declined),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.errorRed,
                                  ),
                                  child: const Text('Відхилити'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: response ==
                                          InterviewResponse.confirmed
                                      ? null
                                      : () => _respond(context, interview,
                                          InterviewResponse.confirmed),
                                  child: const Text('Підтвердити'),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
        );
      },
    );
  }
}
