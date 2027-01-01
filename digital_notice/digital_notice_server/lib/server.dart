import 'dart:io';

import 'package:serverpod_cloud_storage/serverpod_cloud_storage.dart';

import 'src/auth/auth_helper.dart';
import 'src/generated/serverpod.dart';
import 'src/seed.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod with HMAC bearer token authentication.
  final pod = Serverpod(
    args,
    authenticationHandler: AuthHelper.authenticationHandler,
  );

  // Configure cloud storage.
  pod.addCloudStorage(
    await ServerpodCloudProvider.private(
      fallback: () => DatabaseCloudStorage('private'),
    ),
  );
  pod.addCloudStorage(
    await ServerpodCloudProvider.public(
      fallback: () => DatabaseCloudStorage('public'),
    ),
  );

  // Serve the built Flutter web app at the web root when present.
  final webAppDir = Directory('web/app');
  if (webAppDir.existsSync()) {
    pod.webServer.addRoute(FlutterRoute(webAppDir), '/');
  }

  // Start the server.
  await pod.start();

  // Seed default categories and admin account if database is empty.
  await seedDatabase(pod);
}
