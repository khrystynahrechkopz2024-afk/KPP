import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/password_field.dart';
import '../../data/models/user_role.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import 'auth_header.dart';
import 'role_selector.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  UserRole _role = UserRole.seeker;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().signUp(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          role: _role,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: BlocListener<AuthCubit, AuthState>(
        listenWhen: (_, curr) => curr.errorMessage != null,
        listener: (context, state) =>
            showMessage(context, state.errorMessage!, isError: true),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(
                  title: 'Створення акаунта',
                  subtitle: 'Оберіть, як ви користуватиметеся застосунком.',
                ),
                RoleSelector(
                  value: _role,
                  onChanged: (role) => setState(() => _role = role),
                ),
                const SizedBox(height: 24),
                AppTextField(
                  controller: _name,
                  label: _role == UserRole.employer
                      ? 'Ім\'я контактної особи'
                      : 'Ім\'я та прізвище',
                  hint: 'Олена Коваль',
                  icon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  validator: Validators.name,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _email,
                  label: 'Email',
                  hint: 'name@example.com',
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _password,
                  label: 'Пароль',
                  autofillHints: const [AutofillHints.newPassword],
                  validator: Validators.password,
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
                  label: 'Повторіть пароль',
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      Validators.confirmPassword(v, _password.text),
                ),
                const SizedBox(height: 32),
                BlocSelector<AuthCubit, AuthState, bool>(
                  selector: (state) => state.isSubmitting,
                  builder: (context, isSubmitting) => LoadingButton(
                    label: 'Створити акаунт',
                    isLoading: isSubmitting,
                    onPressed: _submit,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Уже маєте акаунт?'),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Увійти'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
