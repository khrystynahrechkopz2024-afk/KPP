import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Етапи розгляду заявки на вакансію.
enum ApplicationStage {
  submitted('Подано', AppTheme.blueSoft, AppTheme.primaryBlue),
  review('На розгляді', AppTheme.greyBg, AppTheme.greyText),
  interview('Співбесіда', AppTheme.orangeBg, AppTheme.orangeText),
  testTask('Тестове завдання', AppTheme.purpleBg, AppTheme.purpleText),
  offer('Пропозиція', AppTheme.successBg, AppTheme.successGreen),
  hired('Прийнято', AppTheme.successBg, AppTheme.successGreen),
  rejected('Відмова', AppTheme.errorBg, AppTheme.errorRed);

  const ApplicationStage(this.label, this.background, this.foreground);

  final String label;
  final Color background;
  final Color foreground;

  /// Заявка завершена й більше не змінює етап.
  bool get isFinal => this == hired || this == rejected;

  static ApplicationStage fromName(String? name) =>
      ApplicationStage.values.firstWhere((s) => s.name == name,
          orElse: () => ApplicationStage.submitted);
}
