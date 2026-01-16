import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class UserProfileProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserProfile? _profile;
  bool _isLoading = false;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;

  Future<void> loadProfile() async {
    final user = await _authService.getCurrentUser();
    _profile = user?.profile;
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        final updatedUser = user.copyWith(
          profile: profile.copyWith(lastUpdated: DateTime.now()),
        );
        await _authService.updateUser(updatedUser);
        _profile = updatedUser.profile;
      }
    } catch (e) {
      // Handle error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMilestone(CareerMilestone milestone) async {
    if (_profile == null) return;

    final updatedMilestones = [..._profile!.milestones, milestone];
    final updatedProfile = _profile!.copyWith(
      milestones: updatedMilestones,
      lastUpdated: DateTime.now(),
    );

    await updateProfile(updatedProfile);
  }

  Future<void> updateSkillLevel(String skill, int level) async {
    if (_profile == null) return;

    final updatedSkillLevels = Map<String, int>.from(_profile!.skillLevels);
    updatedSkillLevels[skill] = level.clamp(1, 10);

    final updatedProfile = _profile!.copyWith(
      skillLevels: updatedSkillLevels,
      lastUpdated: DateTime.now(),
    );

    await updateProfile(updatedProfile);
  }
}

