import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../constants/app_constants.dart';

// User data model
class UserData {
  final String name;
  final String email;
  final String currentSchool;
  final String grade;
  final double gpa;
  final String location;
  final String major;
  final List<String> targetSchools;
  final List<String> interests;
  final Map<String, dynamic>? currentSchoolInfo;
  final Map<String, Map<String, dynamic>> targetSchoolsAnalysis;

  UserData({
    required this.name,
    required this.email,
    required this.currentSchool,
    required this.grade,
    required this.gpa,
    required this.location,
    required this.major,
    required this.targetSchools,
    required this.interests,
    this.currentSchoolInfo,
    this.targetSchoolsAnalysis = const {},
  });

  UserData copyWith({
    String? name,
    String? email,
    String? currentSchool,
    String? grade,
    double? gpa,
    String? location,
    String? major,
    List<String>? targetSchools,
    List<String>? interests,
    Map<String, dynamic>? currentSchoolInfo,
    Map<String, Map<String, dynamic>>? targetSchoolsAnalysis,
  }) {
    return UserData(
      name: name ?? this.name,
      email: email ?? this.email,
      currentSchool: currentSchool ?? this.currentSchool,
      grade: grade ?? this.grade,
      gpa: gpa ?? this.gpa,
      location: location ?? this.location,
      major: major ?? this.major,
      targetSchools: targetSchools ?? this.targetSchools,
      interests: interests ?? this.interests,
      currentSchoolInfo: currentSchoolInfo ?? this.currentSchoolInfo,
      targetSchoolsAnalysis: targetSchoolsAnalysis ?? this.targetSchoolsAnalysis,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'currentSchool': currentSchool,
      'grade': grade,
      'gpa': gpa,
      'location': location,
      'major': major,
      'targetSchools': targetSchools,
      'interests': interests,
      'currentSchoolInfo': currentSchoolInfo,
      'targetSchoolsAnalysis': targetSchoolsAnalysis,
    };
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      currentSchool: json['currentSchool'] ?? '',
      grade: json['grade'] ?? '',
      gpa: (json['gpa'] ?? 0.0).toDouble(),
      location: json['location'] ?? '',
      major: json['major'] ?? '',
      targetSchools: List<String>.from(json['targetSchools'] ?? []),
      interests: List<String>.from(json['interests'] ?? []),
      currentSchoolInfo: json['currentSchoolInfo'],
      targetSchoolsAnalysis: Map<String, Map<String, dynamic>>.from(
        (json['targetSchoolsAnalysis'] ?? {}).map(
          (key, value) => MapEntry(key, Map<String, dynamic>.from(value)),
        ),
      ),
    );
  }

  // Default user data
  factory UserData.defaultUser() {
    return UserData(
      name: 'Student',
      email: '',
      currentSchool: '',
      grade: '9th Grade',
      gpa: 0.0,
      location: '',
      major: '',
      targetSchools: [],
      interests: [],
    );
  }

  // Get initials for profile avatar
  String get initials {
    final names = name.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.isNotEmpty && names[0].isNotEmpty) {
      return names[0][0].toUpperCase();
    }
    return 'U';
  }
}

// User service for managing user data
class UserService extends StateNotifier<UserData> {
  UserService() : super(UserData.defaultUser()) {
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataJson = prefs.getString(AppConstants.userProfileKey);
      
      if (userDataJson != null) {
        final userData = UserData.fromJson(json.decode(userDataJson));
        state = userData;
      }
    } catch (e) {
      // Keep default user data if loading fails
    }
  }

  Future<void> _saveUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userProfileKey, json.encode(state.toJson()));
    } catch (e) {
      // Handle save error
    }
  }

  void updateName(String name) {
    state = state.copyWith(name: name);
    _saveUserData();
  }

  void updateEmail(String email) {
    state = state.copyWith(email: email);
    _saveUserData();
  }

  void updateCurrentSchool(String school, {Map<String, dynamic>? schoolInfo}) {
    state = state.copyWith(
      currentSchool: school,
      currentSchoolInfo: schoolInfo,
    );
    _saveUserData();
  }

  void updateGrade(String grade) {
    state = state.copyWith(grade: grade);
    _saveUserData();
  }

  void updateGpa(double gpa) {
    state = state.copyWith(gpa: gpa);
    _saveUserData();
  }

  void updateLocation(String location) {
    state = state.copyWith(location: location);
    _saveUserData();
  }
  
  void updateMajor(String major) {
    state = state.copyWith(major: major);
    _saveUserData();
  }

  void addTargetSchool(dynamic school, {Map<String, dynamic>? analysis}) {
    final schoolName = school is String ? school : school['name'] ?? school.toString();
    if (!state.targetSchools.contains(schoolName) && state.targetSchools.length < AppConstants.maxTargetSchools) {
      final newTargetSchools = <String>[...state.targetSchools, schoolName];
      final newAnalysis = Map<String, Map<String, dynamic>>.from(state.targetSchoolsAnalysis);
      
      if (analysis != null) {
        newAnalysis[schoolName] = analysis;
      }
      
      state = state.copyWith(
        targetSchools: newTargetSchools,
        targetSchoolsAnalysis: newAnalysis,
      );
      _saveUserData();
    }
  }

  void removeTargetSchool(String school) {
    final newTargetSchools = state.targetSchools.where((s) => s != school).toList();
    final newAnalysis = Map<String, Map<String, dynamic>>.from(state.targetSchoolsAnalysis);
    newAnalysis.remove(school);
    
    state = state.copyWith(
      targetSchools: newTargetSchools,
      targetSchoolsAnalysis: newAnalysis,
    );
    _saveUserData();
  }

  void updateTargetSchoolAnalysis(String school, Map<String, dynamic> analysis) {
    final newAnalysis = Map<String, Map<String, dynamic>>.from(state.targetSchoolsAnalysis);
    newAnalysis[school] = analysis;
    
    state = state.copyWith(targetSchoolsAnalysis: newAnalysis);
    _saveUserData();
  }

  void updateInterests(List<String> interests) {
    state = state.copyWith(interests: interests);
    _saveUserData();
  }

  void addInterest(String interest) {
    if (!state.interests.contains(interest)) {
      final newInterests = [...state.interests, interest];
      state = state.copyWith(interests: newInterests);
      _saveUserData();
    }
  }

  void removeInterest(String interest) {
    final newInterests = state.interests.where((i) => i != interest).toList();
    state = state.copyWith(interests: newInterests);
    _saveUserData();
  }

  // Get target school analysis
  Map<String, dynamic>? getTargetSchoolAnalysis(String school) {
    return state.targetSchoolsAnalysis[school];
  }

  // Check if user has completed onboarding
  bool get hasCompletedOnboarding {
    return state.name.isNotEmpty && 
           state.currentSchool.isNotEmpty && 
           state.targetSchools.isNotEmpty;
  }

  void clearUserData() {
    state = UserData.defaultUser();
    _saveUserData();
  }

}

// Provider for user service
final userServiceProvider = StateNotifierProvider<UserService, UserData>((ref) {
  return UserService();
});
