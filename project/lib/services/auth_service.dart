import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart';
import '../utils/app_theme.dart';
import 'dart:math';

class AuthService extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;

  AuthService() {
    _init();
  }

  void _init() {
    final session = _supabase.auth.currentSession;
    if (session != null) {
      _loadUserProfile();
    }
    
    _supabase.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      if (event == AuthChangeEvent.signedIn) {
        _loadUserProfile();
      } else if (event == AuthChangeEvent.signedOut) {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserProfile() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      final userEmail = _supabase.auth.currentUser?.email;
      if (userId == null || userEmail == null) return;

      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response != null) {
        _currentUser = UserModel.fromJson(response);
      } else {
        // User profile doesn't exist, create it
        final random = Random();
        final baseColor = AppTheme.userColors[random.nextInt(AppTheme.userColors.length)];
        
        await _supabase.from('users').insert({
          'id': userId,
          'name': userEmail.split('@')[0], // Use email prefix as name
          'email': userEmail,
          'base_color': baseColor,
        });

        // Try to load again
        final newResponse = await _supabase
            .from('users')
            .select()
            .eq('id', userId)
            .single();
        
        _currentUser = UserModel.fromJson(newResponse);
      }
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading user profile: $e');
      }
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Generate random base color
      final random = Random();
      final baseColor = AppTheme.userColors[random.nextInt(AppTheme.userColors.length)];

      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Create user profile - use upsert to avoid conflicts
        try {
          await _supabase.from('users').upsert({
            'id': response.user!.id,
            'name': name,
            'email': email,
            'base_color': baseColor,
          });
        } catch (profileError) {
          if (kDebugMode) {
            print('Profile creation error (will retry on load): $profileError');
          }
        }

        await _loadUserProfile();
      }

      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      return null;
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> updateUserColor(String newColor) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return 'User not authenticated';

      await _supabase
          .from('users')
          .update({'base_color': newColor})
          .eq('id', userId);

      // Update local user data
      if (_currentUser != null) {
        _currentUser = UserModel(
          id: _currentUser!.id,
          name: _currentUser!.name,
          email: _currentUser!.email,
          baseColor: newColor,
          createdAt: _currentUser!.createdAt,
        );
        notifyListeners();
      }

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}