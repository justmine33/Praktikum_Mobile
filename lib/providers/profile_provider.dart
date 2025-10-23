import 'package:flutter/foundation.dart';
import '../models/profile.dart';

class ProfileProvider with ChangeNotifier {
  final Map<String, Profile> _userProfiles = {};
  String? _currentUserId;

  Profile get profile {
    if (_currentUserId == null || !_userProfiles.containsKey(_currentUserId)) {
      return const Profile(
        name: "User",
        age: null,
        height: null,
        weight: null,
        gender: null,
        dailyCalories: 2000,
        activityLevel: null,
        goal: null,
      );
    }
    return _userProfiles[_currentUserId!]!;
  }

  void setCurrentUser(String userId) {
    _currentUserId = userId;
    
    if (!_userProfiles.containsKey(userId)) {
      _userProfiles[userId] = const Profile(
        name: "User",
        age: null,
        height: null,
        weight: null,
        gender: null,
        dailyCalories: 2000,
        activityLevel: null,
        goal: null,
      );
    }
    notifyListeners();
  }

  void clearCurrentUser() {
    _currentUserId = null;
    notifyListeners();
  }

  void updateProfile(Profile newProfile) {
    if (_currentUserId == null) return;
    
    _userProfiles[_currentUserId!] = Profile(
      name: newProfile.name ?? profile.name,
      age: newProfile.age ?? profile.age,
      height: newProfile.height ?? profile.height,
      weight: newProfile.weight ?? profile.weight,
      gender: newProfile.gender ?? profile.gender,
      dailyCalories: newProfile.dailyCalories ?? profile.dailyCalories,
      activityLevel: newProfile.activityLevel ?? profile.activityLevel,
      goal: newProfile.goal ?? profile.goal,
    );
    notifyListeners();
  }

  void updateFromCalculator({
    required String name,
    required int age,
    required double height,
    required double weight,
    required Gender gender,
    required double dailyCalories,
    required ActivityLevel activityLevel,
    required Goal goal,
  }) {
    if (_currentUserId == null) return;
    
    _userProfiles[_currentUserId!] = Profile(
      name: name.isNotEmpty ? name : profile.name ?? "User",
      age: age,
      height: height,
      weight: weight,
      gender: gender,
      dailyCalories: dailyCalories,
      activityLevel: activityLevel,
      goal: goal,
    );
    notifyListeners();
  }
}