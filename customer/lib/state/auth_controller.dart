import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String phone; // full number, e.g. "+993 65123456"
  final String firstName;
  final String lastName;
  final String email;
  final String city; // city id from models/city.dart
  final String address;

  const UserProfile({
    required this.phone,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.city,
    required this.address,
  });

  String get fullName => '$firstName $lastName';

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'city': city,
        'address': address,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        phone: j['phone'] as String,
        firstName: j['firstName'] as String,
        lastName: j['lastName'] as String,
        email: j['email'] as String,
        city: j['city'] as String? ?? 'ashgabat',
        address: j['address'] as String? ?? '',
      );
}

/// Local accounts, keyed by phone number. The device remembers every user
/// who registered on it, so a returning number signs straight in after the
/// code check. Real server-side accounts arrive with Firebase phone auth.
class AuthController extends ChangeNotifier {
  static const _usersKey = 'auth_users';
  static const _currentKey = 'auth_current';

  final Map<String, UserProfile> _users = {};
  UserProfile? _current;
  bool _loaded = false;

  UserProfile? get current => _current;
  bool get loaded => _loaded;

  bool isKnown(String phone) => _users.containsKey(phone);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw != null) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        data.forEach((phone, j) {
          _users[phone] = UserProfile.fromJson(j as Map<String, dynamic>);
        });
      } catch (_) {}
    }
    final currentPhone = prefs.getString(_currentKey);
    if (currentPhone != null) _current = _users[currentPhone];
    _loaded = true;
    notifyListeners();
  }

  /// Registers a new user (or updates an existing one) and signs them in.
  Future<void> register(UserProfile profile) async {
    _users[profile.phone] = profile;
    _current = profile;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey,
        jsonEncode(_users.map((k, v) => MapEntry(k, v.toJson()))));
    await prefs.setString(_currentKey, profile.phone);
  }

  /// Signs in a phone number that already registered on this device.
  Future<void> signIn(String phone) async {
    final user = _users[phone];
    if (user == null) return;
    _current = user;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentKey, phone);
  }

  /// Signs out but keeps the account so the number can log back in.
  Future<void> logout() async {
    _current = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentKey);
  }
}
