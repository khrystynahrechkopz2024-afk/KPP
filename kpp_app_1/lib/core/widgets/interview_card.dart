import 'package:flutter/material.dart';

import '../../data/models/interview.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';

/// Картка співбесіди з датою ліворуч.
class InterviewCard extends StatelessWidget {
  const InterviewCard({
    super.key,
    required this.interview,
    required this.onTap,
    this.showCandidate = false,
  });

  final Interview interview;
  final VoidCallback onTap;
  final bool showCandidate;

  @override
  Widget build(BuildContext context) {
    final title =
        showCandidate ? interview.seekerName : interview.companyName;
    final past = !interview.isUpcoming;
    final declined = interview.response == InterviewResponse.declined;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: past ? AppTheme.greyBg : AppTheme.blueSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormatUa.day(interview.start),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: past ? AppTheme.greyText : AppTheme.primaryBlue,
                      ),
                    ),
                    Text(
                      DateFormatUa.shortMonth(interview.start),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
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
                    const SizedBox(height: 2),
                    Text(
                      interview.vacancyTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormatUa.time(interview.start)} – '
                      '${DateFormatUa.time(interview.end)} · '
                      '${interview.format.label}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      interview.response.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: declined
                            ? AppTheme.errorRed
                            : interview.response == InterviewResponse.confirmed
                                ? AppTheme.successGreen
                                : AppTheme.orangeText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
