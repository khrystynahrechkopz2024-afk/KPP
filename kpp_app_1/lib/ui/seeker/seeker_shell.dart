import 'package:flutter/material.dart';

import '../common/interviews_screen.dart';
import '../common/profile_screen.dart';
import '../common/shell_scaffold.dart';
import 'my_applications_screen.dart';
import 'seeker_home_screen.dart';
import 'vacancy_catalog_screen.dart';

/// Головний екран пошукача роботи.
class SeekerShell extends StatelessWidget {
  const SeekerShell({super.key});

  static const homeTab = 0;
  static const vacanciesTab = 1;
  static const applicationsTab = 2;
  static const interviewsTab = 3;

  @override
  Widget build(BuildContext context) {
    return const ShellScaffold(
      tabs: [
        ShellTab(
          label: 'Головна',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          page: SeekerHomeScreen(),
        ),
        ShellTab(
          label: 'Вакансії',
          icon: Icons.search_outlined,
          selectedIcon: Icons.search,
          page: VacancyCatalogScreen(),
        ),
        ShellTab(
          label: 'Заявки',
          icon: Icons.description_outlined,
          selectedIcon: Icons.description,
          page: MyApplicationsScreen(),
        ),
        ShellTab(
          label: 'Співбесіди',
          icon: Icons.event_outlined,
          selectedIcon: Icons.event,
          page: InterviewsScreen(),
        ),
        ShellTab(
          label: 'Профіль',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          page: ProfileScreen(),
        ),
      ],
    );
  }
}
