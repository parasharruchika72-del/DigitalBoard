import 'package:digital_notice_server/src/auth/auth_helper.dart';
import 'package:digital_notice_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Digital Notice endpoints', (sessionBuilder, endpoints) {
    test('registration, login, profile update, and role access control', () async {
      // 1. Register a regular user
      final reg = await endpoints.auth.register(
        sessionBuilder,
        name: 'Alice Student',
        email: 'alice@example.com',
        password: 'password123',
      );
      expect(reg['role'], 'user');
      expect(reg['token'], isNotEmpty);
      final userId = reg['userId']!;

      // 2. Login with valid and invalid credentials
      final loginOk = await endpoints.auth.login(
        sessionBuilder,
        email: 'alice@example.com',
        password: 'password123',
      );
      expect(loginOk['email'], 'alice@example.com');

      await expectLater(
        () => endpoints.auth.login(
          sessionBuilder,
          email: 'alice@example.com',
          password: 'wrong-password',
        ),
        throwsException,
      );

      // 3. Authenticated user session
      final userSession = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          userId,
          {const Scope('user')},
        ),
      );

      final profile = await endpoints.auth.getProfile(userSession);
      expect(profile.name, 'Alice Student');

      final updatedProfile = await endpoints.auth.updateProfile(
        userSession,
        name: 'Alice Updated',
      );
      expect(updatedProfile.name, 'Alice Updated');

      // 4. Standard user cannot perform admin actions
      await expectLater(
        () => endpoints.notice.createCategory(userSession, name: 'Blocked'),
        throwsException,
      );
      await expectLater(
        () => endpoints.notice.getNotices(
          userSession,
          pinnedOnly: false,
          includeUnpublished: true,
        ),
        throwsException,
      );
    });

    test('admin notice CRUD, publish, pin, search, filter, and stats', () async {
      final session = sessionBuilder.build();
      final admin = await UserProfile.db.insertRow(
        session,
        UserProfile(
          name: 'Admin User',
          email: 'admin-test@example.com',
          passwordHash: AuthHelper.hashPassword('Admin@123'),
          role: 'admin',
          createdAt: DateTime.now().toUtc(),
        ),
      );
      final regular = await UserProfile.db.insertRow(
        session,
        UserProfile(
          name: 'Regular User',
          email: 'regular-test@example.com',
          passwordHash: AuthHelper.hashPassword('User@123'),
          role: 'user',
          createdAt: DateTime.now().toUtc(),
        ),
      );

      final adminSession = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          admin.id!.toString(),
          {const Scope('admin')},
        ),
      );
      final userSession = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          regular.id!.toString(),
          {const Scope('user')},
        ),
      );

      // Create category
      final cat = await endpoints.notice.createCategory(
        adminSession,
        name: 'Exams',
        description: 'Exam schedules',
      );
      expect(cat.id, isNotNull);

      // Create draft notice
      final draft = await endpoints.notice.createNotice(
        adminSession,
        title: 'Midterm Schedule',
        description: 'Midterm exams start next Monday.',
        categoryId: cat.id!,
        publishedAt: DateTime.now().toUtc(),
        isPublished: false,
        isPinned: false,
      );
      expect(draft.isPublished, isFalse);

      // User should not see draft
      final userVisibleBefore = await endpoints.notice.getNotices(
        userSession,
        pinnedOnly: false,
        includeUnpublished: false,
      );
      expect(userVisibleBefore, isEmpty);

      // Publish and pin
      final published = await endpoints.notice.togglePublish(adminSession, draft.id!, true);
      expect(published.isPublished, isTrue);

      final pinned = await endpoints.notice.togglePin(adminSession, draft.id!, true);
      expect(pinned.isPinned, isTrue);

      // User can now see, search, and filter by category/pinned
      final found = await endpoints.notice.getNotices(
        userSession,
        search: 'Midterm',
        categoryId: cat.id,
        pinnedOnly: true,
        includeUnpublished: false,
      );
      expect(found.length, 1);
      expect(found.first.title, 'Midterm Schedule');

      // Update notice
      final edited = await endpoints.notice.updateNotice(
        adminSession,
        id: draft.id!,
        title: 'Updated Midterm Schedule',
        description: 'Updated room assignments.',
        categoryId: cat.id!,
        publishedAt: published.publishedAt,
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 7)),
        isPublished: true,
        isPinned: true,
      );
      expect(edited.title, 'Updated Midterm Schedule');

      // Stats
      final stats = await endpoints.notice.getDashboardStats(adminSession);
      expect(stats['totalPublished'], 1);
      expect(stats['pinnedCount'], 1);
      expect(stats['categoryCount'], 1);

      // Delete notice
      final deleted = await endpoints.notice.deleteNotice(adminSession, draft.id!);
      expect(deleted, isTrue);
      final afterDelete = await endpoints.notice.getNotices(
        userSession,
        pinnedOnly: false,
        includeUnpublished: false,
      );
      expect(afterDelete, isEmpty);
    });
  });
}
