import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/media_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/cv_tile.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/info_tile.dart';
import '../../core/widgets/loading_button.dart';
import '../../data/models/job_application.dart';
import '../../data/models/vacancy.dart';
import '../../logic/applications/applications_cubit.dart';
import '../../logic/profile/profile_cubit.dart';

/// Подання заявки з резюме або заміна резюме в наявній заявці.
class ApplyScreen extends StatefulWidget {
  const ApplyScreen({super.key, this.vacancy, this.existing})
      : assert(vacancy != null || existing != null);

  /// Вакансія для нової заявки.
  final Vacancy? vacancy;

  /// Наявна заявка, у якій замінюється резюме.
  final JobApplication? existing;

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  PickedCv? _cv;
  bool _saving = false;
  bool _showError = false;

  bool get _isEditing => widget.existing != null;

  Future<void> _pick() async {
    try {
      final cv = await context.read<MediaPicker>().pickCv();
      if (cv != null) {
        setState(() {
          _cv = cv;
          _showError = false;
        });
      }
    } on MediaException catch (e) {
      if (mounted) showMessage(context, e.message, isError: true);
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Не вдалося відкрити вибір файлу', isError: true);
      }
    }
  }

  Future<void> _submit() async {
    final cv = _cv;
    if (cv == null) {
      setState(() => _showError = true);
      return;
    }
    setState(() => _saving = true);
    final cubit = context.read<ApplicationsCubit>();
    final ok = _isEditing
        ? await cubit.replaceCv(widget.existing!, cv)
        : await cubit.apply(
            vacancy: widget.vacancy!,
            profile: context.read<ProfileCubit>().state.profile,
            cv: cv,
          );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showMessage(context, _isEditing ? 'Резюме замінено' : 'Заявку подано');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.select((ProfileCubit c) => c.state.profile);
    final title = widget.vacancy?.title ?? widget.existing!.vacancyTitle;
    final company =
        widget.vacancy?.companyName ?? widget.existing!.companyName;
    final cv = _cv;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Заміна резюме' : 'Подання заявки'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  Text(company,
                      style: const TextStyle(color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ),
          if (!_isEditing) ...[
            const SizedBox(height: 16),
            const Text(
              'Роботодавець побачить ваші контакти:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryDark,
              ),
            ),
            InfoTile(
              icon: Icons.person_outline,
              label: 'Ім\'я',
              value: profile.name,
            ),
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
          ],
          const SizedBox(height: 16),
          Text(
            _isEditing ? 'Нове резюме *' : 'Резюме (CV) *',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(height: 8),
          if (cv == null)
            _PickArea(hasError: _showError, onTap: _pick)
          else
            CvTile(
              name: cv.name,
              subtitle: cv.sizeLabel,
              onTap: (context) => context.read<MediaPicker>().open(cv.file),
              trailing: IconButton(
                tooltip: 'Обрати інший файл',
                icon: const Icon(Icons.swap_horiz),
                onPressed: _pick,
              ),
            ),
          if (_showError)
            const Padding(
              padding: EdgeInsets.only(top: 6, left: 12),
              child: Text(
                'Додайте файл резюме',
                style: TextStyle(color: AppTheme.errorRed, fontSize: 12),
              ),
            ),
          const SizedBox(height: 32),
          LoadingButton(
            label: _isEditing ? 'Зберегти' : 'Надіслати заявку',
            isLoading: _saving,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// Область для вибору файлу резюме.
class _PickArea extends StatelessWidget {
  const _PickArea({required this.hasError, required this.onTap});

  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: hasError ? AppTheme.errorRed : AppTheme.cardBorder,
          width: hasError ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          child: Column(
            children: [
              Icon(Icons.upload_file, size: 36, color: AppTheme.primaryBlue),
              SizedBox(height: 8),
              Text(
                'Завантажити резюме',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryBlue,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'PDF, DOC або DOCX, до 5 МБ',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
