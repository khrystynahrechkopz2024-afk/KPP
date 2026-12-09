import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/services/analytics_service.dart';
import 'core/services/media_picker.dart';
import 'core/theme/app_theme.dart';
import 'data/models/user_role.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/file_storage_repository.dart';
import 'data/repositories/job_board_repository.dart';
import 'data/repositories/user_repository.dart';
import 'logic/applications/applications_cubit.dart';
import 'logic/auth/auth_cubit.dart';
import 'logic/auth/auth_state.dart';
import 'logic/company/company_cubit.dart';
import 'logic/interviews/interviews_cubit.dart';
import 'logic/profile/profile_cubit.dart';
import 'logic/vacancies/vacancies_cubit.dart';
import 'ui/auth/login_screen.dart';
import 'ui/auth/role_setup_screen.dart';
import 'ui/employer/employer_shell.dart';
import 'ui/seeker/seeker_shell.dart';

class JobTrackerApp extends StatelessWidget {
  const JobTrackerApp({super.key});

  static final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
            create: (_) => FirebaseAuthRepository()),
        RepositoryProvider(create: (_) => UserRepository()),
        RepositoryProvider<JobBoardRepository>(
            create: (_) => FirestoreJobBoardRepository()),
        RepositoryProvider(create: (_) => FileStorageRepository()),
        RepositoryProvider(create: (_) => MediaPicker()),
      ],
      child: BlocProvider(
        create: (context) => AuthCubit(
          authRepository: context.read<AuthRepository>(),
          userRepository: context.read<UserRepository>(),
        ),
        child: MaterialApp(
          title: 'Job Tracker',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          navigatorKey: _navigatorKey,
          navigatorObservers: [AnalyticsService.observer],
          builder: (context, child) => _SessionScope(
            navigatorKey: _navigatorKey,
            child: child!,
          ),
          home: const _AuthGate(),
        ),
      ),
    );
  }
}

/// Створює Cubit-и для авторизованого користувача над навігатором,
/// щоб вони були доступні на всіх екранах. Після виходу вони знищуються.
class _SessionScope extends StatelessWidget {
  const _SessionScope({required this.navigatorKey, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      // Після входу або виходу закриваємо відкриті екрани (реєстрація тощо).
      listener: (_, _) =>
          navigatorKey.currentState?.popUntil((route) => route.isFirst),
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.profile?.uid != curr.profile?.uid,
      builder: (context, state) {
        final user = state.profile;
        if (state.status != AuthStatus.authenticated || user == null) {
          return child;
        }
        final repository = context.read<JobBoardRepository>();
        return MultiBlocProvider(
          key: ValueKey(user.uid),
          providers: [
            BlocProvider(
              create: (context) => ProfileCubit(
                profile: user,
                authRepository: context.read<AuthRepository>(),
                userRepository: context.read<UserRepository>(),
                fileStorage: context.read<FileStorageRepository>(),
              ),
            ),
            BlocProvider(
              create: (_) =>
                  VacanciesCubit(repository: repository, user: user),
            ),
            BlocProvider(
              create: (context) => ApplicationsCubit(
                repository: repository,
                user: user,
                fileStorage: context.read<FileStorageRepository>(),
              ),
            ),
            BlocProvider(
              create: (_) =>
                  InterviewsCubit(repository: repository, user: user),
            ),
            if (user.role == UserRole.employer)
              BlocProvider(
                create: (_) =>
                    CompanyCubit(repository: repository, ownerId: user.uid),
              ),
          ],
          child: child,
        );
      },
    );
  }
}

/// Обирає стартовий екран залежно від стану сеансу та ролі.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.profile?.uid != curr.profile?.uid,
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.unauthenticated:
            return const LoginScreen();
          case AuthStatus.needsRole:
            return const RoleSetupScreen();
          case AuthStatus.authenticated:
            return state.profile!.role == UserRole.employer
                ? const EmployerShell()
                : const SeekerShell();
        }
      },
    );
  }
}
