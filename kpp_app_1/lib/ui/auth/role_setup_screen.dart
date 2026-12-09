import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/widgets/loading_button.dart';
import '../../data/models/user_role.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import 'auth_header.dart';
import 'role_selector.dart';

/// Показується, якщо користувач увійшов на пристрої, де його роль
/// ще не збережена (наприклад, акаунт створено на іншому пристрої).
class RoleSetupScreen extends StatefulWidget {
  const RoleSetupScreen({super.key});

  @override
  State<RoleSetupScreen> createState() => _RoleSetupScreenState();
}

class _RoleSetupScreenState extends State<RoleSetupScreen> {
  UserRole _role = UserRole.seeker;

  @override
  Widget build(BuildContext context) {
    final email = context.select((AuthCubit c) => c.state.pendingEmail) ?? '';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeader(
                title: 'Оберіть роль',
                subtitle: 'Акаунт $email ще не налаштовано на цьому пристрої.',
              ),
              RoleSelector(
                value: _role,
                onChanged: (role) => setState(() => _role = role),
              ),
              const SizedBox(height: 32),
              BlocSelector<AuthCubit, AuthState, bool>(
                selector: (state) => state.isSubmitting,
                builder: (context, isSubmitting) => LoadingButton(
                  label: 'Продовжити',
                  isLoading: isSubmitting,
                  onPressed: () =>
                      context.read<AuthCubit>().completeRoleSetup(_role),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.read<AuthCubit>().signOut(),
                child: const Text('Увійти з іншим акаунтом'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
