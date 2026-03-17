import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';
import '../services/api_service.dart';
import '../config/api_config.dart';
import '../utils/navigation_service.dart';
import '../utils/data_reload.dart';

class AuthProvider with ChangeNotifier {
  AppUser? _user;
  String? _authToken;
  bool _isLoading = false;
  bool _isInitialized = false;

  AppUser? get user => _user;
  String? get authToken => _authToken;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isAuthenticated => _user != null && _authToken != null;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;

  AuthProvider() {
    ApiService.setUnauthorizedHandler(() async {
      // If any API request returns 401, clear local session.
      await signOut();
    });
    _initializeAuth();
  }

  // Initialize authentication state
  Future<void> _initializeAuth() async {
    await _loadUserFromStorage();

    // If we have a token, validate it before letting the app enter.
    if (_authToken != null) {
      try {
        await ApiService.get(ApiConfig.pingUrl, requiresAuth: true);
      } catch (e) {
        // Token expired/revoked/invalid -> force logout.
        await signOut();
      }
    }

    _isInitialized = true;
    notifyListeners();
  }

  // Load user data from local storage
  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      final token = prefs.getString('auth_token');

      if (userJson != null && token != null) {
        _user = AppUser.fromJson(
          Map<String, dynamic>.from(jsonDecode(userJson) as Map),
        );
        _authToken = token;
        ApiService.setAuthToken(token);
        debugPrint(
          'Auth token loaded from storage: ${token.substring(0, 20)}...',
        );
        notifyListeners();
      } else {
        debugPrint('No stored auth token found');
      }
    } catch (e) {
      debugPrint('Error loading user from storage: $e');
    }
  }

  // Save user data to local storage
  Future<void> _saveUserToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_user != null && _authToken != null) {
        await prefs.setString('user', jsonEncode(_user!.toJson()));
        await prefs.setString('auth_token', _authToken!);
      }
    } catch (e) {
      debugPrint('Error saving user to storage: $e');
    }
  }

  // Clear user data from local storage
  Future<void> _clearUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user');
      await prefs.remove('auth_token');
    } catch (e) {
      debugPrint('Error clearing user from storage: $e');
    }
  }

  // Register a new user
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
    String? phone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post(ApiConfig.registerUrl, {
        'email': email,
        'password': password,
        'displayName': displayName,
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      });

      _isLoading = false;
      notifyListeners();

      if (response['success'] == true) {
        debugPrint('Registration successful: ${response['message']}');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Registration error: $e');
      rethrow;
    }
  }

  // Verify email with code
  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post(ApiConfig.verifyEmailUrl, {
        'email': email,
        'code': code,
      });

      _isLoading = false;
      notifyListeners();

      if (response['success'] == true) {
        debugPrint('Email verification successful: ${response['message']}');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Email verification error: $e');
      rethrow;
    }
  }

  // Resend verification code
  Future<void> resendVerificationCode(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post(ApiConfig.resendVerificationUrl, {
        'email': email,
      });

      _isLoading = false;
      notifyListeners();

      if (response['success'] == true) {
        debugPrint('Verification code resent: ${response['message']}');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Resend verification error: $e');
      rethrow;
    }
  }

  // Request password reset code
  Future<void> requestPasswordReset(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post(ApiConfig.forgotPasswordUrl, {
        'email': email,
      });

      _isLoading = false;
      notifyListeners();

      if (response['success'] == true) {
        debugPrint('Password reset requested: ${response['message']}');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Password reset request error: $e');
      rethrow;
    }
  }

  // Reset password with code
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post(ApiConfig.resetPasswordUrl, {
        'email': email,
        'code': code,
        'newPassword': newPassword,
      });

      _isLoading = false;
      notifyListeners();

      if (response['success'] == true) {
        debugPrint('Password reset successful: ${response['message']}');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Password reset error: $e');
      rethrow;
    }
  }

  // Login with email and password
  Future<void> login({required String email, required String password}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post(ApiConfig.loginUrl, {
        'email': email,
        'password': password,
      });

      if (response['success'] == true && response['token'] != null) {
        _authToken = response['token'] as String;
        _user = AppUser.fromJson(response['user'] as Map<String, dynamic>);

        // Set the token in ApiService for future requests
        ApiService.setAuthToken(_authToken);
        debugPrint(
          'Login successful - Token set: ${_authToken!.substring(0, 20)}...',
        );
        debugPrint('User: ${_user!.email}, Admin: ${_user!.isAdmin}');

        // Save to local storage
        await _saveUserToStorage();
        // Ask other providers to refresh their data now that auth changed
        try {
          triggerReload();
        } catch (_) {}

        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    _user = null;
    _authToken = null;
    ApiService.clearAuthToken();
    await _clearUserFromStorage();
    notifyListeners();
    // Reset navigation stack to first route (AppNavigator will show login)
    try {
      navigator?.popUntil((route) => route.isFirst);
    } catch (_) {}
    try {
      triggerReload();
    } catch (_) {}
  }

  // Update user profile (displayName, phone)
  Future<void> updateProfile({
    required String displayName,
    String? phone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.post(ApiConfig.updateProfileUrl, {
        'displayName': displayName,
        if (phone != null) 'phone': phone,
      }, requiresAuth: true);

      if (response['success'] == true && response['user'] != null) {
        _user = AppUser.fromJson(
          Map<String, dynamic>.from(response['user'] as Map),
        );
        await _saveUserToStorage();
      } else {
        // Update local copy optimistically
        _user = AppUser(
          uid: _user?.uid ?? '',
          email: _user?.email ?? '',
          displayName: displayName,
          phone: phone ?? _user?.phone,
          role: _user?.role ?? 'user',
        );
        await _saveUserToStorage();
      }

      try {
        triggerReload();
      } catch (_) {}
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
