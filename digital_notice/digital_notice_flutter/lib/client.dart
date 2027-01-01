import 'dart:async';

import 'package:digital_notice_client/digital_notice_client.dart';
import 'package:flutter/foundation.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

final serverUrl = getServerUrl();

/// Simple in-memory bearer token provider for Serverpod [Client].
class TokenAuthKeyProvider implements ClientAuthKeyProvider {
  String? token;

  @override
  Future<String?> get authHeaderValue async {
    final current = token;
    if (current == null || current.isEmpty) return null;
    return 'Bearer $current';
  }
}

final TokenAuthKeyProvider authKeyProvider = TokenAuthKeyProvider();

late final Client client;

Future<String> _resolveServerUrl() async {
  const envUrl = String.fromEnvironment('SERVER_URL');
  if (envUrl.isNotEmpty) return envUrl;
  if (kIsWeb) {
    final host = Uri.base.host;
    if (host.endsWith('.serverpod.space') && !host.contains('.api.')) {
      final project = host.split('.').first;
      return 'https://$project.api.serverpod.space/';
    }
  }
  return await serverUrl;
}

Future<void> initializeClient() async {
  client = Client(await _resolveServerUrl())
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authKeyProvider = authKeyProvider;
}

/// Global authentication and user session state.
class AuthState extends ChangeNotifier {
  int? userId;
  String? name;
  String? email;
  String role = 'user';
  bool isBusy = false;

  bool get isAuthenticated => authKeyProvider.token != null && userId != null;
  bool get isAdmin => role == 'admin';

  void _applySession(Map<String, String> data) {
    authKeyProvider.token = data['token'];
    userId = int.tryParse(data['userId'] ?? '');
    name = data['name'];
    email = data['email'];
    role = data['role'] ?? 'user';
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    isBusy = true;
    notifyListeners();
    try {
      final data = await client.auth.login(email: email, password: password);
      _applySession(data);
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    isBusy = true;
    notifyListeners();
    try {
      final data = await client.auth.register(
        name: name,
        email: email,
        password: password,
      );
      _applySession(data);
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> updateName(String newName) async {
    final updated = await client.auth.updateProfile(name: newName);
    name = updated.name;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await client.auth.logout();
    } catch (_) {
      // Clear local session regardless of network state.
    }
    authKeyProvider.token = null;
    userId = null;
    name = null;
    email = null;
    role = 'user';
    notifyListeners();
  }
}

final AuthState authState = AuthState();

/// Extracts a clean user-facing error message from an exception.
String formatError(Object error) {
  final text = error.toString();
  if (text.startsWith('Exception: ')) {
    return text.substring('Exception: '.length);
  }
  return text;
}
