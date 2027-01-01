import 'package:serverpod/serverpod.dart';

import 'auth/auth_helper.dart';
import 'generated/protocol.dart';

/// Seeds default categories and a default admin account if missing.
Future<void> seedDatabase(Serverpod pod) async {
  final session = await pod.createSession();
  try {
    final existingCategories = await NoticeCategory.db.count(session);
    if (existingCategories == 0) {
      final now = DateTime.now().toUtc();
      await NoticeCategory.db.insert(session, [
        NoticeCategory(
          name: 'General',
          description: 'General campus and organization announcements',
          createdAt: now,
        ),
        NoticeCategory(
          name: 'Academic',
          description: 'Schedules, coursework, and academic updates',
          createdAt: now,
        ),
        NoticeCategory(
          name: 'Exams',
          description: 'Examination timetables and instructions',
          createdAt: now,
        ),
        NoticeCategory(
          name: 'Events',
          description: 'Workshops, seminars, and cultural events',
          createdAt: now,
        ),
        NoticeCategory(
          name: 'Urgent',
          description: 'High-priority time-sensitive notices',
          createdAt: now,
        ),
      ]);
    }

    final existingAdmin = await UserProfile.db.findFirstRow(
      session,
      where: (t) => t.role.equals('admin'),
    );
    if (existingAdmin == null) {
      await UserProfile.db.insertRow(
        session,
        UserProfile(
          name: 'System Admin',
          email: 'admin@digitalboard.local',
          passwordHash: AuthHelper.hashPassword('Admin@123'),
          role: 'admin',
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }
  } finally {
    await session.close();
  }
}
