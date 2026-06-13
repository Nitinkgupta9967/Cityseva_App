import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  String name;
  String phone;
  String email;
  String address;
  String city;
  String photoUrl;

  UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.photoUrl,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'city': city,
    'photoUrl': photoUrl,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] ?? 'Nitin User',
    phone: json['phone'] ?? '+91 98765 43210',
    email: json['email'] ?? 'nitin@example.com',
    address: json['address'] ?? '123, Civil Lines',
    city: json['city'] ?? 'Nagpur',
    photoUrl: json['photoUrl'] ?? 'https://i.pravatar.cc/150?u=nitin',
  );
}

class UserProvider extends ChangeNotifier {
  UserProfile _profile = UserProfile(
    name: 'Nitin',
    phone: '+91 98765 43210',
    email: 'nitin@example.com',
    address: '123, Civil Lines',
    city: 'Nagpur',
    photoUrl: 'https://i.pravatar.cc/150?u=nitin',
  );

  UserProvider() {
    _loadProfile();
  }

  UserProfile get profile => _profile;

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('user_profile');
    if (data != null) {
      _profile = UserProfile.fromJson(jsonDecode(data));
      notifyListeners();
    }
  }

  Future<void> updateProfile(UserProfile newProfile) async {
    _profile = newProfile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_profile', jsonEncode(_profile.toJson()));
    notifyListeners();
  }

  Future<void> logout() async {
    // In a real app, clear tokens. Here we just reset or notify.
    notifyListeners();
  }
}
