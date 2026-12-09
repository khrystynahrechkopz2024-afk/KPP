import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/loading_button.dart';
import '../../data/models/vacancy.dart';
import '../../logic/company/company_cubit.dart';
import '../../logic/vacancies/vacancies_cubit.dart';

/// Створення та редагування вакансії. Видалення доступне лише
/// в режимі редагування.
class VacancyFormScreen extends StatefulWidget {
  const VacancyFormScreen({super.key, this.existing});

  final Vacancy? existing;

  @override
  State<VacancyFormScreen> createState() => _VacancyFormScreenState();
}

class _VacancyFormScreenState extends State<VacancyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _city;
  late final TextEditingController _salary;
  late final TextEditingController _description;
  late EmploymentType _type;
  late bool _isOpen;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final v = widget.existing;
    _title = TextEditingController(text: v?.title ?? '');
    _city = TextEditingController(text: v?.city ?? '');
    _salary = TextEditingController(text: v?.salary ?? '');
    _description = TextEditingController(text: v?.description ?? '');
    _type = v?.type ?? EmploymentType.fullTime;
    _isOpen = v?.isOpen ?? true;
  }

  @override
  void dispose() {
    _title.dispose();
    _city.dispose();
    _salary.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final company = context.read<CompanyCubit>().state.company;
    if (company == null) {
      showMessage(context, 'Спочатку створіть профіль компанії', isError: true);
      return;
    }
    setState(() => _saving = true);
    final cubit = context.read<VacanciesCubit>();
    final ok = await cubit.save(
      company: company,
      existing: widget.existing,
      title: _title.text,
      city: _city.text,
      salary: _salary.text,
      description: _description.text,
      type: _type,
      isOpen: _isOpen,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showMessage(context,
          _isEditing ? 'Зміни збережено' : 'Вакансію опубліковано');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка', isError: true);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити вакансію?',
      message: 'Вакансію, усі заявки на неї та пов\'язані співбесіди буде '
          'видалено. Якщо потрібно лише припинити набір, закрийте вакансію.',
      confirmLabel: 'Видалити',
    );
    if (!confirmed || !mounted) return;
    final cubit = context.read<VacanciesCubit>();
    final ok = await cubit.delete(widget.existing!);
    if (!mounted) return;
    if (ok) {
      showMessage(context, 'Вакансію видалено');
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редагування вакансії' : 'Нова вакансія'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              controller: _title,
              label: 'Назва посади *',
              hint: 'Junior Flutter Developer',
              icon: Icons.work_outline,
              validator: (v) =>
                  Validators.required(v, 'Назва посади') ??
                  Validators.maxLength(v, 100),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _city,
              label: 'Місто',
              hint: 'Львів або «Віддалено»',
              icon: Icons.location_on_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.maxLength(v, 60),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _salary,
              label: 'Заробітна плата',
              hint: '30 000 – 40 000 грн',
              icon: Icons.payments_outlined,
              validator: (v) => Validators.maxLength(v, 60),
            ),
            const SizedBox(height: 20),
            const Text(
              'Тип зайнятості',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in EmploymentType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _description,
              label: 'Опис *',
              hint: 'Обов\'язки, вимоги до кандидата, умови роботи',
              maxLines: 8,
              validator: (v) =>
                  Validators.required(v, 'Опис') ??
                  Validators.maxLength(v, 3000),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Приймати заявки'),
              subtitle: Text(_isOpen
                  ? 'Вакансію бачать пошукачі'
                  : 'Вакансію приховано з каталогу'),
              value: _isOpen,
              onChanged: (value) => setState(() => _isOpen = value),
            ),
            const SizedBox(height: 24),
            LoadingButton(
              label: _isEditing ? 'Зберегти зміни' : 'Опублікувати',
              isLoading: _saving,
              onPressed: _save,
            ),
            if (_isEditing) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _saving ? null : _delete,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.errorRed,
                  side: const BorderSide(color: AppTheme.errorRed),
                ),
                child: const Text('Видалити вакансію'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
