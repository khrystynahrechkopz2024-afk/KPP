import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/services/media_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/loading_button.dart';
import '../../core/widgets/user_avatar.dart';
import '../../logic/profile/profile_cubit.dart';
import '../../logic/profile/profile_state.dart';

/// Редагування профілю: фото, ім'я, телефон і місто.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  /// Готові зображення для фото профілю (HTTPS-посилання).
  static const presetAvatars = [
    'https://i.pravatar.cc/300?img=5',
    'https://i.pravatar.cc/300?img=9',
    'https://i.pravatar.cc/300?img=12',
    'https://i.pravatar.cc/300?img=32',
    'https://i.pravatar.cc/300?img=47',
    'https://i.pravatar.cc/300?img=59',
  ];

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _city;
  String? _selectedPhoto;
  File? _pickedPhoto;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileCubit>().state.profile;
    _name = TextEditingController(text: profile.name);
    _phone = TextEditingController(text: profile.phone);
    _city = TextEditingController(text: profile.city);
    _selectedPhoto = profile.photoUrl;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    try {
      final file = await context.read<MediaPicker>().pickPhoto();
      if (file != null) setState(() => _pickedPhoto = file);
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Не вдалося відкрити галерею', isError: true);
      }
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<ProfileCubit>();
    final initialPhoto = cubit.state.profile.photoUrl;

    var ok = await cubit.updateProfile(
      name: _name.text,
      phone: _phone.text,
      city: _city.text,
    );
    if (ok && _pickedPhoto != null) {
      ok = await cubit.uploadPhoto(_pickedPhoto!);
    } else if (ok && _selectedPhoto != null && _selectedPhoto != initialPhoto) {
      ok = await cubit.setPhotoUrl(_selectedPhoto!);
    }
    if (!mounted) return;
    if (ok) {
      showMessage(context, 'Профіль оновлено');
      Navigator.pop(context);
    } else {
      showMessage(context, cubit.state.message ?? 'Помилка збереження',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.read<ProfileCubit>().state.profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Редагування профілю')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: _pickedPhoto != null
                  ? CircleAvatar(
                      radius: 48,
                      backgroundImage: FileImage(_pickedPhoto!),
                    )
                  : UserAvatar(
                      initials: profile.initials,
                      photoUrl: _selectedPhoto,
                      size: 96,
                    ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Завантажити з галереї'),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Або оберіть готове зображення',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryDark,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final url in EditProfileScreen.presetAvatars)
                  _AvatarOption(
                    url: url,
                    selected: _pickedPhoto == null && _selectedPhoto == url,
                    onTap: () => setState(() {
                      _selectedPhoto = url;
                      _pickedPhoto = null;
                    }),
                  ),
              ],
            ),
            const Divider(height: 40),
            AppTextField(
              controller: _name,
              label: 'Ім\'я та прізвище',
              hint: 'Олена Коваль',
              icon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: Validators.name,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _phone,
              label: 'Телефон',
              hint: '+380501234567',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.optionalPhone,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _city,
              label: 'Місто',
              hint: 'Львів',
              icon: Icons.location_on_outlined,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.words,
              validator: (v) => Validators.maxLength(v, 60),
            ),
            const SizedBox(height: 32),
            BlocSelector<ProfileCubit, ProfileState, bool>(
              selector: (state) => state.isSaving,
              builder: (context, isSaving) => LoadingButton(
                label: 'Зберегти',
                isLoading: isSaving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarOption extends StatelessWidget {
  const _AvatarOption({
    required this.url,
    required this.selected,
    required this.onTap,
  });

  final String url;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppTheme.primaryBlue : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: UserAvatar(initials: '', photoUrl: url, size: 48),
      ),
    );
  }
}
