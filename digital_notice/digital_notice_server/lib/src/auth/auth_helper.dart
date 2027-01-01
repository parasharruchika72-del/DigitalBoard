import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Password hashing and HMAC-SHA256 session token utilities.
class AuthHelper {
  static const Duration tokenTtl = Duration(days: 7);

  static String _getSecret(Session session) {
    return session.passwords['serviceSecret'] ?? 'digital-notice-dev-secret';
  }

  /// Hashes a plain-text password with a random 16-byte salt.
  static String hashPassword(String password) {
    final random = Random.secure();
    final saltBytes = Uint8List.fromList(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
    final salt = base64UrlEncode(saltBytes);
    final digest = sha256.convert(utf8.encode('$salt:$password')).toString();
    return '$salt:$digest';
  }

  /// Verifies a plain-text password against a stored `salt:hash` value.
  static bool verifyPassword(String password, String? storedHash) {
    if (storedHash == null || !storedHash.contains(':')) return false;
    final parts = storedHash.split(':');
    if (parts.length != 2) return false;
    final salt = parts[0];
    final expected = parts[1];
    final actual = sha256.convert(utf8.encode('$salt:$password')).toString();
    return _constantTimeEquals(actual, expected);
  }

  /// Creates an HMAC-SHA256 signed token for [user].
  static String createToken(Session session, UserProfile user) {
    final userId = user.id;
    if (userId == null) {
      throw StateError('Cannot create token for unsaved user.');
    }
    final expiresAtMs = DateTime.now().toUtc().add(tokenTtl).millisecondsSinceEpoch;
    final payload = base64UrlEncode(utf8.encode('$userId|${user.role}|$expiresAtMs'));
    final sig = _sign(payload, _getSecret(session));
    return '$payload.$sig';
  }

  /// Serverpod [AuthenticationHandler] callback that validates bearer tokens.
  static Future<AuthenticationInfo?> authenticationHandler(
    Session session,
    String key,
  ) async {
    final token = key.startsWith('Bearer ') ? key.substring(7).trim() : key.trim();
    final dotIdx = token.indexOf('.');
    if (dotIdx <= 0) return null;

    final payload = token.substring(0, dotIdx);
    final sig = token.substring(dotIdx + 1);
    final expectedSig = _sign(payload, _getSecret(session));
    if (!_constantTimeEquals(sig, expectedSig)) return null;

    try {
      final decoded = utf8.decode(base64Url.decode(payload));
      final parts = decoded.split('|');
      if (parts.length != 3) return null;

      final userId = int.tryParse(parts[0]);
      final role = parts[1];
      final expiresAtMs = int.tryParse(parts[2]);
      if (userId == null || expiresAtMs == null) return null;

      if (DateTime.now().toUtc().millisecondsSinceEpoch > expiresAtMs) {
        return null;
      }

      return AuthenticationInfo(
        userId.toString(),
        {Scope(role)},
        authId: userId.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Returns the currently authenticated [UserProfile] or throws an exception.
  static Future<UserProfile> requireUser(Session session) async {
    final authInfo = session.authenticated;
    if (authInfo == null) {
      throw Exception('Authentication required.');
    }
    final userId = int.tryParse(authInfo.userIdentifier);
    if (userId == null) {
      throw Exception('Invalid authentication session.');
    }
    final user = await UserProfile.db.findById(session, userId);
    if (user == null) {
      throw Exception('User account not found.');
    }
    return user;
  }

  /// Ensures the caller is an authenticated admin and returns their profile.
  static Future<UserProfile> requireAdmin(Session session) async {
    final user = await requireUser(session);
    if (user.role != 'admin') {
      throw Exception('Admin access required.');
    }
    return user;
  }

  static String _sign(String payload, String secret) {
    final hmac = Hmac(sha256, utf8.encode(secret));
    return base64UrlEncode(hmac.convert(utf8.encode(payload)).bytes);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
