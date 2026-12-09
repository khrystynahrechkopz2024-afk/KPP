import 'package:flutter/material.dart';

import '../../data/models/job_application.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';

/// Хронологія зміни етапів заявки (найновіший етап — угорі).
class StageTimeline extends StatelessWidget {
  const StageTimeline({super.key, required this.history});

  final List<StageChange> history;

  @override
  Widget build(BuildContext context) {
    final items = history.reversed.toList();
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: i == 0
                          ? items[i].stage.foreground
                          : AppTheme.cardBorder,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (i != items.length - 1)
                    Container(width: 2, height: 36, color: AppTheme.cardBorder),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].stage.label,
                        style: TextStyle(
                          fontWeight:
                              i == 0 ? FontWeight.w700 : FontWeight.w500,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      Text(
                        DateFormatUa.dateTime(items[i].date),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
