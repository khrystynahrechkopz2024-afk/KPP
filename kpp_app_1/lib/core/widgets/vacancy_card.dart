import 'package:flutter/material.dart';

import '../../data/models/vacancy.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import 'status_chip.dart';

/// Картка вакансії у списку. Уся картка є натискною областю.
class VacancyCard extends StatelessWidget {
  const VacancyCard({
    super.key,
    required this.vacancy,
    required this.onTap,
    this.trailing,
  });

  final Vacancy vacancy;
  final VoidCallback onTap;

  /// Додаткова мітка праворуч (наприклад, «Подано» чи кількість заявок).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      vacancy.companyName,
      if (vacancy.city.isNotEmpty) vacancy.city,
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      vacancy.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(
                    label: vacancy.type.label,
                    background: AppTheme.greyBg,
                    foreground: AppTheme.greyText,
                  ),
                  if (vacancy.salary.isNotEmpty)
                    StatusChip(
                      label: vacancy.salary,
                      background: AppTheme.successBg,
                      foreground: AppTheme.successGreen,
                    ),
                  Text(
                    DateFormatUa.date(vacancy.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
