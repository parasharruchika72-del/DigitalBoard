/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class Notice
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Notice._({
    this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.authorId,
    required this.authorName,
    required this.publishedAt,
    this.expiresAt,
    bool? isPublished,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : isPublished = isPublished ?? false,
       isPinned = isPinned ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Notice({
    int? id,
    required String title,
    required String description,
    required int categoryId,
    required String categoryName,
    required int authorId,
    required String authorName,
    required DateTime publishedAt,
    DateTime? expiresAt,
    bool? isPublished,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _NoticeImpl;

  factory Notice.fromJson(Map<String, dynamic> jsonSerialization) {
    return Notice(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      categoryId: jsonSerialization['categoryId'] as int,
      categoryName: jsonSerialization['categoryName'] as String,
      authorId: jsonSerialization['authorId'] as int,
      authorName: jsonSerialization['authorName'] as String,
      publishedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['publishedAt'],
      ),
      expiresAt: jsonSerialization['expiresAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['expiresAt']),
      isPublished: jsonSerialization['isPublished'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isPublished']),
      isPinned: jsonSerialization['isPinned'] == null
          ? null
          : _isc.BoolJsonExtension.fromJson(jsonSerialization['isPinned']),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String title;

  String description;

  int categoryId;

  String categoryName;

  int authorId;

  String authorName;

  DateTime publishedAt;

  DateTime? expiresAt;

  bool isPublished;

  bool isPinned;

  DateTime createdAt;

  DateTime updatedAt;

  /// Returns a shallow copy of this [Notice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Notice copyWith({
    int? id,
    String? title,
    String? description,
    int? categoryId,
    String? categoryName,
    int? authorId,
    String? authorName,
    DateTime? publishedAt,
    DateTime? expiresAt = const _isc.$UndefinedDateTime(),
    bool? isPublished,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Notice',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'authorId': authorId,
      'authorName': authorName,
      'publishedAt': publishedAt.toJson(),
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
      'isPublished': isPublished,
      'isPinned': isPinned,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Notice',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'authorId': authorId,
      'authorName': authorName,
      'publishedAt': publishedAt.toJson(),
      if (expiresAt != null) 'expiresAt': expiresAt?.toJson(),
      'isPublished': isPublished,
      'isPinned': isPinned,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NoticeImpl extends Notice {
  _NoticeImpl({
    int? id,
    required String title,
    required String description,
    required int categoryId,
    required String categoryName,
    required int authorId,
    required String authorName,
    required DateTime publishedAt,
    DateTime? expiresAt,
    bool? isPublished,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         title: title,
         description: description,
         categoryId: categoryId,
         categoryName: categoryName,
         authorId: authorId,
         authorName: authorName,
         publishedAt: publishedAt,
         expiresAt: expiresAt,
         isPublished: isPublished,
         isPinned: isPinned,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [Notice]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Notice copyWith({
    Object? id = _Undefined,
    String? title,
    String? description,
    int? categoryId,
    String? categoryName,
    int? authorId,
    String? authorName,
    DateTime? publishedAt,
    DateTime? expiresAt = const _isc.$UndefinedDateTime(),
    bool? isPublished,
    bool? isPinned,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Notice(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      publishedAt: publishedAt ?? this.publishedAt,
      expiresAt: expiresAt is _isc.UndefinedSentinel
          ? this.expiresAt
          : expiresAt,
      isPublished: isPublished ?? this.isPublished,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
