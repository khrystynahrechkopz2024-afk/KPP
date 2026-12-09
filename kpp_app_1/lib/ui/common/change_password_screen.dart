import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/password_field.dart';
import '../../logic/profile/profile_cubit.dart';
import '../../logic/profile/profile_state.dart';

/// Зміна пароля з повторним підтвердженням поточного пароля.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<ProfileCubit>();
    final ok = await cubit.changePassword(
      currentPassword: _current.text,
      newPassword: _new.text,
    );
    if (!mounted) return;
    if (ok) {
      showMessage(context, 'Пароль змінено');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Не вдалося змінити пароль',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Зміна пароля')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PasswordField(
              controller: _current,
              label: 'Поточний пароль',
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Введіть поточний пароль' : null,
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _new,
              label: 'Новий пароль',
              autofillHints: const [AutofillHints.newPassword],
              validator: (v) {
                final error = Validators.password(v);
                if (error != null) return error;
                if (v == _current.text) {
                  return 'Новий пароль має відрізнятися від поточного';
                }
                return null;
              },
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Text(
                'Щонайменше 8 символів, літера та цифра, без пробілів.',
                style: TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _confirm,
              label: 'Повторіть новий пароль',
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              validator: (v) => Validators.confirmPassword(v, _new.text),
            ),
            const SizedBox(height: 32),
            BlocSelector<ProfileCubit, ProfileState, bool>(
              selector: (state) => state.isSaving,
              builder: (context, isSaving) => LoadingButton(
                label: 'Змінити пароль',
                isLoading: isSaving,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
