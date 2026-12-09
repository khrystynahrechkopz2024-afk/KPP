import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/loading_button.dart';
import '../../data/models/interview.dart';
import '../../data/models/job_application.dart';
import '../../logic/interviews/interviews_cubit.dart';

/// Призначення або зміна співбесіди. Дата й час обираються
/// системними діалогами.
class InterviewFormScreen extends StatefulWidget {
  const InterviewFormScreen({
    super.key,
    required this.application,
    this.existing,
  });

  final JobApplication application;
  final Interview? existing;

  @override
  State<InterviewFormScreen> createState() => _InterviewFormScreenState();
}

class _InterviewFormScreenState extends State<InterviewFormScreen> {
  static const _durations = [30, 45, 60, 90];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _location;
  late final TextEditingController _notes;
  DateTime? _date;
  TimeOfDay? _time;
  late int _duration;
  late InterviewFormat _format;
  bool _saving = false;
  bool _dateError = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final i = widget.existing;
    _location = TextEditingController(text: i?.location ?? '');
    _notes = TextEditingController(text: i?.notes ?? '');
    _duration = i?.durationMinutes ?? 60;
    _format = i?.format ?? InterviewFormat.online;
    if (i != null) {
      _date = DateTime(i.start.year, i.start.month, i.start.day);
      _time = TimeOfDay.fromDateTime(i.start);
    }
  }

  @override
  void dispose() {
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime? get _start => (_date == null || _time == null)
      ? null
      : DateTime(
          _date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  String get _locationLabel => switch (_format) {
        InterviewFormat.online => 'Посилання на зустріч',
        InterviewFormat.office => 'Адреса',
        InterviewFormat.phone => 'Номер телефону',
      };

  String get _locationHint => switch (_format) {
        InterviewFormat.online => 'https://meet.google.com/abc-defg-hij',
        InterviewFormat.office => 'вул. Шевченка, 10, офіс 5',
        InterviewFormat.phone => '+380501234567',
      };

  String? _validateLocation(String? value) => switch (_format) {
        InterviewFormat.online => Validators.optionalHttpsUrl(value),
        InterviewFormat.phone => Validators.optionalPhone(value),
        InterviewFormat.office => Validators.maxLength(value, 200),
      };

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final start = _start;
    final validFields = _formKey.currentState!.validate();
    final validDate = start != null && start.isAfter(DateTime.now());
    setState(() => _dateError = !validDate);
    if (!validFields || start == null || !validDate) return;

    setState(() => _saving = true);
    final cubit = context.read<InterviewsCubit>();
    final ok = await cubit.save(
      application: widget.application,
      existing: widget.existing,
      start: start,
      durationMinutes: _duration,
      format: _format,
      location: _location.text,
      notes: _notes.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showMessage(
          context, _isEditing ? 'Співбесіду змінено' : 'Співбесіду призначено');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Зміна співбесіди' : 'Нова співбесіда'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${widget.application.seekerName} · '
              '${widget.application.vacancyTitle}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _PickerTile(
                    icon: Icons.event_outlined,
                    label: 'Дата *',
                    value: _date == null ? null : DateFormatUa.date(_date!),
                    placeholder: 'Оберіть дату',
                    hasError: _dateError && _date == null,
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerTile(
                    icon: Icons.schedule_outlined,
                    label: 'Час *',
                    value: _time?.format(context),
                    placeholder: 'Оберіть час',
                    hasError: _dateError && _time == null,
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            if (_dateError)
              const Padding(
                padding: EdgeInsets.only(top: 6, left: 12),
                child: Text(
                  'Оберіть дату й час у майбутньому',
                  style: TextStyle(color: AppTheme.errorRed, fontSize: 12),
                ),
              ),
            const SizedBox(height: 20),
            const _Label('Тривалість'),
            Wrap(
              spacing: 8,
              children: [
                for (final d in _durations)
                  ChoiceChip(
                    label: Text('$d хв'),
                    selected: _duration == d,
                    onSelected: (_) => setState(() => _duration = d),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const _Label('Формат'),
            Wrap(
              spacing: 8,
              children: [
                for (final f in InterviewFormat.values)
                  ChoiceChip(
                    label: Text(f.label),
                    selected: _format == f,
                    onSelected: (_) => setState(() => _format = f),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            AppTextField(
              key: ValueKey(_format),
              controller: _location,
              label: _locationLabel,
              hint: _locationHint,
              icon: Icons.place_outlined,
              validator: _validateLocation,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _notes,
              label: 'Примітки для кандидата',
              hint: 'Що підготувати, з ким буде зустріч',
              maxLines: 4,
              validator: (v) => Validators.maxLength(v, 500),
            ),
            const SizedBox(height: 32),
            LoadingButton(
              label: _isEditing ? 'Зберегти зміни' : 'Призначити',
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryDark,
        ),
      ),
    );
  }
}

/// Поле, що відкриває системний діалог вибору дати або часу.
class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.placeholder,
    required this.hasError,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final String placeholder;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          enabledBorder: hasError
              ? OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppTheme.errorRed, width: 1.5),
                )
              : null,
        ),
        child: Text(
          value ?? placeholder,
          style: TextStyle(
            color: value == null ? AppTheme.hint : AppTheme.primaryDark,
          ),
        ),
      ),
    );
  }
}
