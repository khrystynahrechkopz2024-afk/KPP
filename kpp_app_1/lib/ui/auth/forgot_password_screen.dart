import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/loading_button.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import 'auth_header.dart';

/// Відновлення пароля: Firebase надсилає лист із посиланням для зміни пароля.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().sendPasswordReset(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: BlocListener<AuthCubit, AuthState>(
        listenWhen: (_, curr) =>
            curr.errorMessage != null || curr.infoMessage != null,
        listener: (context, state) {
          if (state.errorMessage != null) {
            showMessage(context, state.errorMessage!, isError: true);
          } else {
            setState(() => _sent = true);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(
                  title: 'Відновлення пароля',
                  subtitle: 'Вкажіть email, з яким ви реєструвалися. '
                      'Ми надішлемо посилання для встановлення нового пароля.',
                ),
                AppTextField(
                  controller: _email,
                  label: 'Email',
                  hint: 'name@example.com',
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: Validators.email,
                ),
                if (_sent) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.successBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.mark_email_read_outlined,
                            color: AppTheme.successGreen),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Якщо акаунт із цим email існує, лист уже надіслано. '
                            'Перевірте також папку «Спам».',
                            style: TextStyle(color: AppTheme.successGreen),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                BlocSelector<AuthCubit, AuthState, bool>(
                  selector: (state) => state.isSubmitting,
                  builder: (context, isSubmitting) => LoadingButton(
                    label: _sent ? 'Надіслати ще раз' : 'Надіслати посилання',
                    isLoading: isSubmitting,
                    onPressed: _submit,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Повернутися до входу'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
