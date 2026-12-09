import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/loading_button.dart';
import '../../data/models/company.dart';
import '../../logic/company/company_cubit.dart';
import '../../logic/company/company_state.dart';

/// Створення та редагування профілю компанії.
class CompanyFormScreen extends StatefulWidget {
  const CompanyFormScreen({super.key, this.existing});

  final Company? existing;

  @override
  State<CompanyFormScreen> createState() => _CompanyFormScreenState();
}

class _CompanyFormScreenState extends State<CompanyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _city;
  late final TextEditingController _website;
  late final TextEditingController _email;
  late final TextEditingController _description;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _name = TextEditingController(text: c?.name ?? '');
    _city = TextEditingController(text: c?.city ?? '');
    _website = TextEditingController(text: c?.website ?? '');
    _email = TextEditingController(text: c?.email ?? '');
    _description = TextEditingController(text: c?.description ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _website.dispose();
    _email.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<CompanyCubit>();
    final ok = await cubit.save(
      name: _name.text,
      city: _city.text,
      website: _website.text,
      email: _email.text,
      description: _description.text,
    );
    if (!mounted) return;
    if (ok) {
      showMessage(context, _isEditing ? 'Зміни збережено' : 'Компанію створено');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка', isError: true);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити компанію?',
      message: 'Разом із компанією буде видалено всі її вакансії, заявки '
          'кандидатів і співбесіди. Цю дію не можна скасувати.',
      confirmLabel: 'Видалити',
    );
    if (!confirmed || !mounted) return;
    final cubit = context.read<CompanyCubit>();
    final ok = await cubit.delete();
    if (!mounted) return;
    if (ok) {
      showMessage(context, 'Компанію видалено');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редагування компанії' : 'Нова компанія'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              controller: _name,
              label: 'Назва компанії *',
              hint: 'ТОВ «Приклад»',
              icon: Icons.apartment_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  Validators.required(v, 'Назва') ??
                  Validators.maxLength(v, 80),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _city,
              label: 'Місто',
              hint: 'Київ',
              icon: Icons.location_on_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.maxLength(v, 60),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _website,
              label: 'Вебсайт',
              hint: 'https://company.com',
              icon: Icons.language,
              keyboardType: TextInputType.url,
              validator: Validators.optionalHttpsUrl,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _email,
              label: 'Email для кандидатів',
              hint: 'hr@company.com',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.optionalEmail,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _description,
              label: 'Про компанію',
              hint: 'Чим займається компанія, скільки людей у команді',
              maxLines: 5,
              validator: (v) => Validators.maxLength(v, 1000),
            ),
            const SizedBox(height: 32),
            BlocSelector<CompanyCubit, CompanyState, bool>(
              selector: (state) => state.isSaving,
              builder: (context, isSaving) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LoadingButton(
                    label: _isEditing ? 'Зберегти зміни' : 'Створити компанію',
                    isLoading: isSaving,
                    onPressed: _save,
                  ),
                  if (_isEditing) ...[
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: isSaving ? null : _delete,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.errorRed,
                        side: const BorderSide(color: AppTheme.errorRed),
                      ),
                      child: const Text('Видалити компанію'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
