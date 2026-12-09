import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/file_storage_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../safe_emit.dart';
import 'profile_state.dart';

/// Редагування даних профілю, фото та зміна пароля.
class ProfileCubit extends Cubit<ProfileState> with SafeEmit<ProfileState> {
  ProfileCubit({
    required UserProfile profile,
    required AuthRepository authRepository,
    required UserRepository userRepository,
    required FileStorageRepository fileStorage,
  })  : _auth = authRepository,
        _users = userRepository,
        _files = fileStorage,
        super(ProfileState(profile: profile));

  final AuthRepository _auth;
  final UserRepository _users;
  final FileStorageRepository _files;

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String city,
  }) async {
    emit(state.copyWith(action: ProfileAction.saving));
    try {
      final current = state.profile;
      if (name.trim() != current.name) {
        await _auth.updateDisplayName(name);
      }
      await _users.update(current.uid, {
        'name': name.trim(),
        'phone': phone.trim(),
        'city': city.trim(),
      });
      emit(state.copyWith(
        profile: current.copyWith(
          name: name.trim(),
          phone: phone.trim(),
          city: city.trim(),
        ),
        action: ProfileAction.saved,
        message: 'Профіль оновлено',
      ));
      return true;
    } on AuthFailure catch (e) {
      emit(state.copyWith(action: ProfileAction.failed, message: e.message));
      return false;
    } catch (_) {
      emit(state.copyWith(
        action: ProfileAction.failed,
        message: 'Не вдалося зберегти профіль. Перевірте з\'єднання.',
      ));
      return false;
    }
  }

  /// Встановлює фото за готовим посиланням.
  Future<bool> setPhotoUrl(String url) => _savePhoto(() async => url);

  /// Завантажує фото з галереї у Firebase Storage.
  Future<bool> uploadPhoto(File file) => _savePhoto(
      () => _files.uploadAvatar(uid: state.profile.uid, file: file));

  Future<bool> _savePhoto(Future<String> Function() getUrl) async {
    emit(state.copyWith(action: ProfileAction.saving));
    try {
      final url = await getUrl();
      await _auth.updatePhotoUrl(url);
      await _users.update(state.profile.uid, {'photoUrl': url});
      emit(state.copyWith(
        profile: state.profile.copyWith(photoUrl: url),
        action: ProfileAction.saved,
        message: 'Фото профілю оновлено',
      ));
      return true;
    } on AuthFailure catch (e) {
      emit(state.copyWith(action: ProfileAction.failed, message: e.message));
      return false;
    } catch (_) {
      emit(state.copyWith(
        action: ProfileAction.failed,
        message: 'Не вдалося завантажити фото',
      ));
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(state.copyWith(action: ProfileAction.saving));
    try {
      await _auth.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      emit(state.copyWith(
        action: ProfileAction.saved,
        message: 'Пароль змінено',
      ));
      return true;
    } on AuthFailure catch (e) {
      emit(state.copyWith(action: ProfileAction.failed, message: e.message));
      return false;
    }
  }
}
