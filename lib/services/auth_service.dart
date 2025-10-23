import 'package:flutter/foundation.dart';

class AuthService with ChangeNotifier {
  bool _isLoggedIn = false;
  String? _userId;
  String? _userEmail;
  String? _userName;


  final List<Map<String, String>> _registeredUsers = [];

  bool get isLoggedIn => _isLoggedIn;
  String? get userId => _userId;
  String? get userEmail => _userEmail;
  String? get userName => _userName;

  Future<bool> signUp(String name, String email, String password, String confirmPassword) async {
    await Future.delayed(const Duration(seconds: 1));

    if (name.isEmpty || email.isEmpty || password.isEmpty || password != confirmPassword) {
      return false;
    }

    final existingUser = _registeredUsers.any((user) => user['email'] == email);
    if (existingUser) return false;

    _registeredUsers.add({
      'name': name,
      'email': email,
      'password': password,
    });

    _isLoggedIn = true;
    _userId = DateTime.now().millisecondsSinceEpoch.toString();
    _userEmail = email;
    _userName = name;
    notifyListeners();
    return true;
  }

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    final user = _registeredUsers.firstWhere(
      (user) => user['email'] == email && user['password'] == password,
      orElse: () => {},
    );

    if (user.isNotEmpty) {
      _isLoggedIn = true;
      _userEmail = email;
      _userName = user['name'];
      _userId = DateTime.now().millisecondsSinceEpoch.toString();
      notifyListeners();
      return true;
    }

    return false;
  }

  void logout() {
    _isLoggedIn = false;
    _userId = null;
    _userEmail = null;
    _userName = null;
    notifyListeners();
  }

  Future<bool> checkAuthStatus() async {
  await Future.delayed(const Duration(milliseconds: 500));
  return _isLoggedIn;
}
}
