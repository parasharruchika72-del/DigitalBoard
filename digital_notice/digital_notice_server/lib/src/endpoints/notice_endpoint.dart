import 'package:serverpod/serverpod.dart';

import '../auth/auth_helper.dart';
import '../generated/protocol.dart';

/// Provides notice CRUD, publishing, pinning, search, filtering, and dashboard stats.
class NoticeEndpoint extends Endpoint {
  /// Returns all notice categories sorted alphabetically.
  Future<List<NoticeCategory>> getCategories(Session session) async {
    await AuthHelper.requireUser(session);
    return NoticeCategory.db.find(
      session,
      orderBy: (t) => t.name,
    );
  }

  /// Creates a new notice category (Admin only).
  Future<NoticeCategory> createCategory(
    Session session, {
    required String name,
    String? description,
  }) async {
    await AuthHelper.requireAdmin(session);
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw Exception('Category name is required.');
    }
    final existing = await NoticeCategory.db.findFirstRow(
      session,
      where: (t) => t.name.ilike(trimmed),
    );
    if (existing != null) {
      throw Exception('Category "$trimmed" already exists.');
    }
    return NoticeCategory.db.insertRow(
      session,
      NoticeCategory(
        name: trimmed,
        description: description?.trim(),
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  /// Returns notices filtered by search text, category, and pin state.
  /// Non-admin users only see published, non-expired notices.
  Future<List<Notice>> getNotices(
    Session session, {
    String? search,
    int? categoryId,
    bool pinnedOnly = false,
    bool includeUnpublished = false,
  }) async {
    final user = await AuthHelper.requireUser(session);
    if (includeUnpublished && user.role != 'admin') {
      throw Exception('Admin access required to view unpublished notices.');
    }

    final now = DateTime.now().toUtc();
    final query = search?.trim().toLowerCase();

    final notices = await Notice.db.find(
      session,
      where: (t) {
        Expression<dynamic> expr = Constant.bool(true);
        if (!includeUnpublished) {
          expr = expr &
              t.isPublished.equals(true) &
              (t.expiresAt.equals(null) | (t.expiresAt > now));
        }
        if (categoryId != null) {
          expr = expr & t.categoryId.equals(categoryId);
        }
        if (pinnedOnly) {
          expr = expr & t.isPinned.equals(true);
        }
        if (query != null && query.isNotEmpty) {
          expr = expr & (t.title.ilike('%$query%') | t.description.ilike('%$query%'));
        }
        return expr;
      },
      orderByList: (t) => [
        t.isPinned.desc(),
        t.publishedAt.desc(),
      ],
    );

    return notices;
  }

  /// Returns a single notice by [id], enforcing visibility for non-admins.
  Future<Notice> getNoticeById(Session session, int id) async {
    final user = await AuthHelper.requireUser(session);
    final notice = await Notice.db.findById(session, id);
    if (notice == null) {
      throw Exception('Notice not found.');
    }

    final isExpired =
        notice.expiresAt != null && notice.expiresAt!.isBefore(DateTime.now().toUtc());
    if (user.role != 'admin' && (!notice.isPublished || isExpired)) {
      throw Exception('You do not have permission to view this notice.');
    }
    return notice;
  }

  /// Creates a new notice (Admin only).
  Future<Notice> createNotice(
    Session session, {
    required String title,
    required String description,
    required int categoryId,
    required DateTime publishedAt,
    DateTime? expiresAt,
    bool isPublished = false,
    bool isPinned = false,
  }) async {
    final admin = await AuthHelper.requireAdmin(session);
    final trimmedTitle = title.trim();
    final trimmedDesc = description.trim();
    if (trimmedTitle.isEmpty || trimmedDesc.isEmpty) {
      throw Exception('Title and description are required.');
    }
    if (expiresAt != null && expiresAt.isBefore(publishedAt)) {
      throw Exception('Expiry date cannot be before publishing date.');
    }

    final category = await NoticeCategory.db.findById(session, categoryId);
    if (category == null) {
      throw Exception('Selected category does not exist.');
    }

    final now = DateTime.now().toUtc();
    return Notice.db.insertRow(
      session,
      Notice(
        title: trimmedTitle,
        description: trimmedDesc,
        categoryId: category.id!,
        categoryName: category.name,
        authorId: admin.id!,
        authorName: admin.name,
        publishedAt: publishedAt.toUtc(),
        expiresAt: expiresAt?.toUtc(),
        isPublished: isPublished,
        isPinned: isPinned,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  /// Updates an existing notice (Admin only).
  Future<Notice> updateNotice(
    Session session, {
    required int id,
    required String title,
    required String description,
    required int categoryId,
    required DateTime publishedAt,
    DateTime? expiresAt,
    required bool isPublished,
    required bool isPinned,
  }) async {
    await AuthHelper.requireAdmin(session);
    final existing = await Notice.db.findById(session, id);
    if (existing == null) {
      throw Exception('Notice not found.');
    }

    final trimmedTitle = title.trim();
    final trimmedDesc = description.trim();
    if (trimmedTitle.isEmpty || trimmedDesc.isEmpty) {
      throw Exception('Title and description are required.');
    }
    if (expiresAt != null && expiresAt.isBefore(publishedAt)) {
      throw Exception('Expiry date cannot be before publishing date.');
    }

    final category = await NoticeCategory.db.findById(session, categoryId);
    if (category == null) {
      throw Exception('Selected category does not exist.');
    }

    existing
      ..title = trimmedTitle
      ..description = trimmedDesc
      ..categoryId = category.id!
      ..categoryName = category.name
      ..publishedAt = publishedAt.toUtc()
      ..expiresAt = expiresAt?.toUtc()
      ..isPublished = isPublished
      ..isPinned = isPinned
      ..updatedAt = DateTime.now().toUtc();

    return Notice.db.updateRow(session, existing);
  }

  /// Deletes a notice by [id] (Admin only).
  Future<bool> deleteNotice(Session session, int id) async {
    await AuthHelper.requireAdmin(session);
    final deleted = await Notice.db.deleteWhere(
      session,
      where: (t) => t.id.equals(id),
    );
    if (deleted.isEmpty) {
      throw Exception('Notice not found.');
    }
    return true;
  }

  /// Toggles published status of a notice (Admin only).
  Future<Notice> togglePublish(Session session, int id, bool isPublished) async {
    await AuthHelper.requireAdmin(session);
    final notice = await Notice.db.findById(session, id);
    if (notice == null) {
      throw Exception('Notice not found.');
    }
    notice
      ..isPublished = isPublished
      ..updatedAt = DateTime.now().toUtc();
    return Notice.db.updateRow(session, notice);
  }

  /// Toggles pinned status of a notice (Admin only).
  Future<Notice> togglePin(Session session, int id, bool isPinned) async {
    await AuthHelper.requireAdmin(session);
    final notice = await Notice.db.findById(session, id);
    if (notice == null) {
      throw Exception('Notice not found.');
    }
    notice
      ..isPinned = isPinned
      ..updatedAt = DateTime.now().toUtc();
    return Notice.db.updateRow(session, notice);
  }

  /// Returns dashboard summary counts.
  Future<Map<String, int>> getDashboardStats(Session session) async {
    final user = await AuthHelper.requireUser(session);
    final now = DateTime.now().toUtc();

    final publishedCount = await Notice.db.count(
      session,
      where: (t) =>
          t.isPublished.equals(true) &
          (t.expiresAt.equals(null) | (t.expiresAt > now)),
    );
    final pinnedCount = await Notice.db.count(
      session,
      where: (t) =>
          t.isPublished.equals(true) &
          t.isPinned.equals(true) &
          (t.expiresAt.equals(null) | (t.expiresAt > now)),
    );
    final categoryCount = await NoticeCategory.db.count(session);

    final stats = <String, int>{
      'totalPublished': publishedCount,
      'pinnedCount': pinnedCount,
      'categoryCount': categoryCount,
    };

    if (user.role == 'admin') {
      stats['draftCount'] = await Notice.db.count(
        session,
        where: (t) => t.isPublished.equals(false),
      );
    }

    return stats;
  }
}
