// auth_provider.dart - COMPLETE UPDATED FILE
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;
  String? _currentUserId;
  String? _currentUserEmail;
  String? _currentUserDisplayName;

  // Store registered users in memory (in a real app, this would be a database)
  final Map<String, Map<String, String>> _registeredUsers = {};

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;
  String? get currentUserId => _currentUserId;
  String? get currentUserEmail => _currentUserEmail;
  String? get currentUserDisplayName => _currentUserDisplayName;

  AuthProvider() {
    _loadAuthState();
    _loadRegisteredUsers();
  }

  Future<void> _loadRegisteredUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('registeredUsers');
      if (usersJson != null) {
        // In a real app, you'd parse JSON properly
        // For now, we'll keep it simple
        print('Loaded registered users from storage');
      }
    } catch (e) {
      print('Error loading registered users: $e');
    }
  }

  Future<void> _saveRegisteredUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // In a real app, you'd save as JSON
      // For now, we'll keep users in memory during session
    } catch (e) {
      print('Error saving registered users: $e');
    }
  }

  Future<void> _loadAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedAuthState = prefs.getBool('isAuthenticated') ?? false;
      final savedUserId = prefs.getString('userId');
      final savedUserEmail = prefs.getString('userEmail');
      final savedDisplayName = prefs.getString('displayName');

      if (savedAuthState && savedUserId != null) {
        _isAuthenticated = true;
        _currentUserId = savedUserId;
        _currentUserEmail = savedUserEmail;
        _currentUserDisplayName = savedDisplayName;
        notifyListeners();
      }
    } catch (e) {
      print('Error loading auth state: $e');
    }
  }

  Future<void> _saveAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isAuthenticated', _isAuthenticated);
      if (_currentUserId != null) {
        await prefs.setString('userId', _currentUserId!);
      }
      if (_currentUserEmail != null) {
        await prefs.setString('userEmail', _currentUserEmail!);
      }
      if (_currentUserDisplayName != null) {
        await prefs.setString('displayName', _currentUserDisplayName!);
      }
    } catch (e) {
      print('Error saving auth state: $e');
    }
  }

  Future<void> _clearAuthState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('isAuthenticated');
      await prefs.remove('userId');
      await prefs.remove('userEmail');
      await prefs.remove('displayName');
    } catch (e) {
      print('Error clearing auth state: $e');
    }
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    _error = null;

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Check if user exists and password matches
    if (_registeredUsers.containsKey(email) &&
        _registeredUsers[email]!['password'] == password) {
      _isAuthenticated = true;
      _currentUserId = _generateUserId(email);
      _currentUserEmail = email;
      _currentUserDisplayName = _registeredUsers[email]!['displayName'];
      _error = null;

      // Save auth state
      await _saveAuthState();

      print('✅ User logged in: $_currentUserEmail (ID: $_currentUserId)');
    } else {
      _isAuthenticated = false;
      _currentUserId = null;
      _currentUserEmail = null;
      _currentUserDisplayName = null;

      if (email.isEmpty || password.isEmpty) {
        _error = 'Please enter both email and password';
      } else if (!_registeredUsers.containsKey(email)) {
        _error = 'No account found with this email';
      } else {
        _error = 'Invalid password';
      }
    }

    _setLoading(false);
  }

  Future<void> signUpWithEmailAndPassword(String email, String password, String displayName) async {
    _setLoading(true);
    _error = null;

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    // Validate inputs
    if (email.isEmpty || password.isEmpty || displayName.isEmpty) {
      _error = 'Please fill all fields';
      _setLoading(false);
      return;
    }

    if (password.length < 6) {
      _error = 'Password must be at least 6 characters';
      _setLoading(false);
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _error = 'Please enter a valid email address';
      _setLoading(false);
      return;
    }

    // Check if email already exists
    if (_registeredUsers.containsKey(email)) {
      _isAuthenticated = false;
      _currentUserId = null;
      _currentUserEmail = null;
      _currentUserDisplayName = null;
      _error = 'An account with this email already exists';
    } else {
      // Register new user
      _registeredUsers[email] = {
        'password': password,
        'displayName': displayName,
      };

      _isAuthenticated = true;
      _currentUserId = _generateUserId(email);
      _currentUserEmail = email;
      _currentUserDisplayName = displayName;
      _error = null;

      // Save registered users
      await _saveRegisteredUsers();
      // Save auth state
      await _saveAuthState();

      print('✅ User signed up: $displayName (ID: $_currentUserId)');
    }

    _setLoading(false);
  }

  Future<void> logout() async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 500));

    print('🚪 User logging out: $_currentUserEmail');

    _isAuthenticated = false;
    _currentUserId = null;
    _currentUserEmail = null;
    _currentUserDisplayName = null;
    _error = null;

    // Clear saved auth state
    await _clearAuthState();

    _setLoading(false);
  }

  String _generateUserId(String email) {
    // Generate a consistent user ID from email
    return email.hashCode.abs().toString();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}