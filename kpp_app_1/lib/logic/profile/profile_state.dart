import '../../data/models/user_profile.dart';

enum ProfileAction { none, saving, saved, failed }

class ProfileState {
  const ProfileState({
    required this.profile,
    this.action = ProfileAction.none,
    this.message,
  });

  final UserProfile profile;
  final ProfileAction action;
  final String? message;

  bool get isSaving => action == ProfileAction.saving;

  ProfileState copyWith({
    UserProfile? profile,
    ProfileAction? action,
    String? message,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      action: action ?? this.action,
      message: message,
    );
  }
}
