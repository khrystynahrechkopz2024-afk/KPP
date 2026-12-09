import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/info_tile.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/user_role.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/profile/profile_cubit.dart';
import '../../logic/profile/profile_state.dart';
import '../employer/company_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

/// Профіль користувача. Для роботодавця додатково містить перехід до компанії.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Вийти з акаунта?',
      message: 'Щоб продовжити роботу, потрібно буде увійти знову.',
      confirmLabel: 'Вийти',
    );
    if (confirmed && context.mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }

  void _open(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          final isEmployer = profile.role == UserRole.employer;
          final hasContacts =
              profile.phone.isNotEmpty || profile.city.isNotEmpty;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      UserAvatar(
                        initials: profile.initials,
                        photoUrl: profile.photoUrl,
                        size: 88,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        profile.name.isEmpty ? profile.email : profile.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      StatusChip(
                        label: profile.role.label,
                        background: AppTheme.blueSoft,
                        foreground: AppTheme.primaryBlue,
                      ),
                      const Divider(height: 32),
                      InfoTile(
                        icon: Icons.mail_outline,
                        label: 'Email',
                        value: profile.email,
                      ),
                      InfoTile(
                        icon: Icons.phone_outlined,
                        label: 'Телефон',
                        value: profile.phone,
                      ),
                      InfoTile(
                        icon: Icons.location_on_outlined,
                        label: 'Місто',
                        value: profile.city,
                      ),
                      if (!hasContacts)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'Додайте телефон і місто, щоб із вами було '
                            'простіше зв\'язатися.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Редагувати профіль'),
                      subtitle: const Text('Ім\'я, контакти, фото'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(context, const EditProfileScreen()),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Змінити пароль'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          _open(context, const ChangePasswordScreen()),
                    ),
                    if (isEmployer) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.apartment_outlined),
                        title: const Text('Моя компанія'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(context, const CompanyScreen()),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _signOut(context),
                icon: const Icon(Icons.logout),
                label: const Text('Вийти з акаунта'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.errorRed,
                  side: const BorderSide(color: AppTheme.errorRed),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
