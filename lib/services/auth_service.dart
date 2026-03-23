// services/auth_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../database/hive_boxes.dart';
import '../models/user.dart';

class AuthService {
  final uuid = const Uuid();

  // Sign Up
  Future<User?> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      // Check if user already exists
      final existingUser = HiveBoxes.getUserBox()
          .values
          .where((u) => u.email.toLowerCase() == email.toLowerCase())
          .toList();

      if (existingUser.isNotEmpty) {
        throw Exception('User with this email already exists');
      }

      // Create new user
      final user = User(
        id: uuid.v4(),
        email: email.trim().toLowerCase(),
        password: _hashPassword(password), // Simple hash for demo
        fullName: fullName.trim(),
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
      );

      // Save to Hive
      await HiveBoxes.getUserBox().put(user.id, user);

      // Set as current session
      await _saveSession(user.id);

      return user;
    } catch (e) {
      if (kDebugMode) {
        print('Sign up error: $e');
      }
      rethrow;
    }
  }

  // Login
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      // Find user by email
      final user = HiveBoxes.getUserBox()
          .values
          .where((u) => u.email.toLowerCase() == email.toLowerCase())
          .toList();

      if (user.isEmpty) {
        throw Exception('User not found');
      }

      final foundUser = user.first;

      // Verify password
      if (foundUser.password != _hashPassword(password)) {
        throw Exception('Invalid password');
      }

      // Update last login
      foundUser.lastLogin = DateTime.now();
      await foundUser.save();

      // Set session
      await _saveSession(foundUser.id);

      return foundUser;
    } catch (e) {
      if (kDebugMode) {
        print('Login error: $e');
      }
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    await _clearSession();
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    final userId = await _getSession();
    if (userId == null) return null;

    return HiveBoxes.getUserBox().get(userId);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final userId = await _getSession();
    return userId != null;
  }

  // Update user profile
  Future<void> updateUser(User user) async {
    await user.save();
  }

  // Change password
  Future<bool> changePassword({
    required String userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    final user = HiveBoxes.getUserBox().get(userId);
    if (user == null) return false;

    if (user.password != _hashPassword(oldPassword)) {
      throw Exception('Current password is incorrect');
    }

    user.password = _hashPassword(newPassword);
    await user.save();
    return true;
  }

  // Delete account
  Future<void> deleteAccount(String userId) async {
    final user = HiveBoxes.getUserBox().get(userId);
    if (user != null) {
      await user.delete();
      await _clearSession();
    }
  }

  // Simple password hashing (for demo only - in production use proper hashing)
  String _hashPassword(String password) {
    // This is a VERY simple hash for demonstration
    // In production, use proper hashing like bcrypt
    return base64.encode(utf8.encode(password));
  }

  // Session management (using Hive or SharedPreferences)
  Future<void> _saveSession(String userId) async {
    // For now, we'll use a simple Hive box for session
    await HiveBoxes.getSessionBox().put('currentUser', userId);
  }

  Future<String?> _getSession() async {
    return HiveBoxes.getSessionBox().get('currentUser');
  }

  Future<void> _clearSession() async {
    await HiveBoxes.getSessionBox().delete('currentUser');
  }

  // Get all users (for admin purposes)
  List<User> getAllUsers() {
    return HiveBoxes.getUserBox().values.toList();
  }
}