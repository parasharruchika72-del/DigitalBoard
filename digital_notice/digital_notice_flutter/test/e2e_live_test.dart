import 'dart:io';

import 'package:digital_notice_client/digital_notice_client.dart';
import 'package:digital_notice/client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    HttpOverrides.global = null;
  });

  test('End-to-end auth, role access, and notice CRUD against live server', () async {
    final tokenProvider = TokenAuthKeyProvider();
    final api = Client('http://localhost:8080/')..authKeyProvider = tokenProvider;

    // 1. Login as seeded admin
    final adminSession = await api.auth.login(
      email: 'admin@digitalboard.local',
      password: 'Admin@123',
    );
    expect(adminSession['role'], 'admin');
    tokenProvider.token = adminSession['token'];

    // 2. Verify seeded categories exist
    final categories = await api.notice.getCategories();
    expect(categories, isNotEmpty);
    final categoryId = categories.first.id!;

    // 3. Create draft notice, publish, pin, update, search, stats, delete
    final created = await api.notice.createNotice(
      title: 'Live E2E Test Notice',
      description: 'Testing real Serverpod + PostgreSQL persistence.',
      categoryId: categoryId,
      publishedAt: DateTime.now().toUtc(),
      isPublished: false,
      isPinned: false,
    );
    expect(created.id, isNotNull);
    expect(created.isPublished, isFalse);

    final published = await api.notice.togglePublish(created.id!, true);
    expect(published.isPublished, isTrue);

    final pinned = await api.notice.togglePin(created.id!, true);
    expect(pinned.isPinned, isTrue);

    final stats = await api.notice.getDashboardStats();
    expect((stats['totalPublished'] ?? 0) >= 1, isTrue);

    // 4. Register a standard user (with unique email) and verify role restrictions
    final uniqueEmail = 'user_${DateTime.now().millisecondsSinceEpoch}@example.com';
    final userSession = await api.auth.register(
      name: 'Test Student',
      email: uniqueEmail,
      password: 'password123',
    );
    expect(userSession['role'], 'user');
    tokenProvider.token = userSession['token'];

    final visibleToUser = await api.notice.getNotices(
      search: 'Live E2E Test Notice',
      pinnedOnly: true,
      includeUnpublished: false,
    );
    expect(visibleToUser.any((n) => n.id == created.id), isTrue);

    // User cannot delete or create notices
    await expectLater(
      () => api.notice.deleteNotice(created.id!),
      throwsException,
    );

    // 5. Switch back to admin and clean up test notice
    tokenProvider.token = adminSession['token'];
    final deleted = await api.notice.deleteNotice(created.id!);
    expect(deleted, isTrue);

    // 6. Logout
    expect(await api.auth.logout(), isTrue);
  });
}
