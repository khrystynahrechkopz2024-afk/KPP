import 'package:flutter/material.dart';

import '../../data/models/job_application.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import 'status_chip.dart';

/// Картка заявки. Для пошукача показує вакансію та компанію,
/// для роботодавця — кандидата та вакансію.
class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.onTap,
    this.showCandidate = false,
  });

  final JobApplication application;
  final VoidCallback onTap;
  final bool showCandidate;

  @override
  Widget build(BuildContext context) {
    final title =
        showCandidate ? application.seekerName : application.vacancyTitle;
    final subtitle = showCandidate
        ? application.vacancyTitle
        : application.companyName;
    final stage = application.stage;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$subtitle · ${DateFormatUa.date(application.updatedAt)}',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(
                label: stage.label,
                background: stage.background,
                foreground: stage.foreground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
