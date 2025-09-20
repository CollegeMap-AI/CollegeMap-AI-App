import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String _url = 'https://jsmppiylmvkhhaqvauyz.supabase.co/';
  static const String _anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpzbXBwaXlsbXZraGhhcXZhdXl6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTgzOTcyMjcsImV4cCI6MjA3Mzk3MzIyN30.dYd-rXzVNWxx4sr8LyWW0Y9J6puUQ3I9zh1SmKTtwII';
  
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: _url,
      anonKey: _anonKey,
    );
  }
  
  static SupabaseClient get client => Supabase.instance.client;
  
  /// Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: metadata,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  /// Sign out
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }
  
  /// Get current user
  User? get currentUser => client.auth.currentUser;
  
  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;
  
  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;
  
  /// Create or update user profile
  Future<void> createUserProfile({
    required String userId,
    required String name,
    required String email,
    String? currentSchool,
    int? grade,
    double? gpa,
    String? major,
    List<String>? interests,
    List<String>? targetSchools,
    String? location,
  }) async {
    try {
      await client.from('user_profiles').upsert({
        'id': userId,
        'name': name,
        'email': email,
        'current_school': currentSchool,
        'grade': grade,
        'gpa': gpa,
        'major': major,
        'interests': interests,
        'target_schools': targetSchools,
        'location': location,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }
  
  /// Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      rethrow;
    }
  }
  
  /// Update user profile
  Future<void> updateUserProfile({
    required String userId,
    Map<String, dynamic>? updates,
  }) async {
    try {
      if (updates != null && updates.isNotEmpty) {
        updates['updated_at'] = DateTime.now().toIso8601String();
        await client
            .from('user_profiles')
            .update(updates)
            .eq('id', userId);
      }
    } catch (e) {
      rethrow;
    }
  }
}
