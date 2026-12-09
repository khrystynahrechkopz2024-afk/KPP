import 'package:flutter/material.dart';

import '../common/interviews_screen.dart';
import '../common/profile_screen.dart';
import '../common/shell_scaffold.dart';
import 'candidates_screen.dart';
import 'employer_home_screen.dart';
import 'my_vacancies_screen.dart';

/// Головний екран роботодавця.
class EmployerShell extends StatelessWidget {
  const EmployerShell({super.key});

  static const homeTab = 0;
  static const vacanciesTab = 1;
  static const candidatesTab = 2;
  static const interviewsTab = 3;

  @override
  Widget build(BuildContext context) {
    return const ShellScaffold(
      tabs: [
        ShellTab(
          label: 'Головна',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          page: EmployerHomeScreen(),
        ),
        ShellTab(
          label: 'Вакансії',
          icon: Icons.work_outline,
          selectedIcon: Icons.work,
          page: MyVacanciesScreen(),
        ),
        ShellTab(
          label: 'Кандидати',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
          page: CandidatesScreen(),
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
