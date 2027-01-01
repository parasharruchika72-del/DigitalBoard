import 'package:serverpod/serverpod.dart';

import '../auth/auth_helper.dart';
import '../generated/protocol.dart';

/// Handles user registration, login, logout, and profile management.
class AuthEndpoint extends Endpoint {
  /// Registers a new standard user account and returns auth session details.
  Future<Map<String, String>> register(
    Session session, {
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    if (trimmedName.isEmpty) {
      throw Exception('Name is required.');
    }
    if (!normalizedEmail.contains('@') || !normalizedEmail.contains('.')) {
      throw Exception('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }

    final existing = await UserProfile.db.findFirstRow(
      session,
      where: (t) => t.email.equals(normalizedEmail),
    );
    if (existing != null) {
      throw Exception('An account with this email already exists.');
    }

    final created = await UserProfile.db.insertRow(
      session,
      UserProfile(
        name: trimmedName,
        email: normalizedEmail,
        passwordHash: AuthHelper.hashPassword(password),
        role: 'user',
        createdAt: DateTime.now().toUtc(),
      ),
    );

    final token = AuthHelper.createToken(session, created);
    return {
      'token': token,
      'userId': created.id.toString(),
      'name': created.name,
      'email': created.email,
      'role': created.role,
    };
  }

  /// Authenticates an existing user and returns auth session details.
  Future<Map<String, String>> login(
    Session session, {
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required.');
    }

    final user = await UserProfile.db.findFirstRow(
      session,
      where: (t) => t.email.equals(normalizedEmail),
    );
    if (user == null || !AuthHelper.verifyPassword(password, user.passwordHash)) {
      throw Exception('Invalid email or password.');
    }

    final token = AuthHelper.createToken(session, user);
    return {
      'token': token,
      'userId': user.id.toString(),
      'name': user.name,
      'email': user.email,
      'role': user.role,
    };
  }

  /// Logs out the current session (stateless token cleared client-side).
  Future<bool> logout(Session session) async {
    return true;
  }

  /// Returns the authenticated user's profile.
  Future<UserProfile> getProfile(Session session) async {
    return AuthHelper.requireUser(session);
  }

  /// Updates the authenticated user's display name.
  Future<UserProfile> updateProfile(
    Session session, {
    required String name,
  }) async {
    final user = await AuthHelper.requireUser(session);
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw Exception('Name cannot be empty.');
    }
    user.name = trimmedName;
    return UserProfile.db.updateRow(session, user);
  }
}
