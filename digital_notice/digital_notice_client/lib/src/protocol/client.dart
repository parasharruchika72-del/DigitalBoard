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
import 'dart:async' as _ida;
import 'package:digital_notice_client/src/protocol/greetings/greeting.dart'
    as _i2usm68o;
import 'package:digital_notice_client/src/protocol/notice.dart' as _izltpsgs;
import 'package:digital_notice_client/src/protocol/notice_category.dart'
    as _i61s5s3v;
import 'package:digital_notice_client/src/protocol/user_profile.dart'
    as _icec6emq;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Handles user registration, login, logout, and profile management.
/// {@category Endpoint}
class EndpointAuth extends _isc.EndpointRef {
  EndpointAuth(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'auth';

  /// Registers a new standard user account and returns auth session details.
  _ida.Future<Map<String, String>> register({
    required String name,
    required String email,
    required String password,
  }) => caller.callServerEndpoint<Map<String, String>>(
    'auth',
    'register',
    {
      'name': name,
      'email': email,
      'password': password,
    },
  );

  /// Authenticates an existing user and returns auth session details.
  _ida.Future<Map<String, String>> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<Map<String, String>>(
    'auth',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Logs out the current session (stateless token cleared client-side).
  _ida.Future<bool> logout() => caller.callServerEndpoint<bool>(
    'auth',
    'logout',
    {},
  );

  /// Returns the authenticated user's profile.
  _ida.Future<_icec6emq.UserProfile> getProfile() =>
      caller.callServerEndpoint<_icec6emq.UserProfile>(
        'auth',
        'getProfile',
        {},
      );

  /// Updates the authenticated user's display name.
  _ida.Future<_icec6emq.UserProfile> updateProfile({required String name}) =>
      caller.callServerEndpoint<_icec6emq.UserProfile>(
        'auth',
        'updateProfile',
        {'name': name},
      );
}

/// Provides notice CRUD, publishing, pinning, search, filtering, and dashboard stats.
/// {@category Endpoint}
class EndpointNotice extends _isc.EndpointRef {
  EndpointNotice(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'notice';

  /// Returns all notice categories sorted alphabetically.
  _ida.Future<List<_i61s5s3v.NoticeCategory>> getCategories() =>
      caller.callServerEndpoint<List<_i61s5s3v.NoticeCategory>>(
        'notice',
        'getCategories',
        {},
      );

  /// Creates a new notice category (Admin only).
  _ida.Future<_i61s5s3v.NoticeCategory> createCategory({
    required String name,
    String? description,
  }) => caller.callServerEndpoint<_i61s5s3v.NoticeCategory>(
    'notice',
    'createCategory',
    {
      'name': name,
      'description': description,
    },
  );

  /// Returns notices filtered by search text, category, and pin state.
  /// Non-admin users only see published, non-expired notices.
  _ida.Future<List<_izltpsgs.Notice>> getNotices({
    String? search,
    int? categoryId,
    required bool pinnedOnly,
    required bool includeUnpublished,
  }) => caller.callServerEndpoint<List<_izltpsgs.Notice>>(
    'notice',
    'getNotices',
    {
      'search': search,
      'categoryId': categoryId,
      'pinnedOnly': pinnedOnly,
      'includeUnpublished': includeUnpublished,
    },
  );

  /// Returns a single notice by [id], enforcing visibility for non-admins.
  _ida.Future<_izltpsgs.Notice> getNoticeById(int id) =>
      caller.callServerEndpoint<_izltpsgs.Notice>(
        'notice',
        'getNoticeById',
        {'id': id},
      );

  /// Creates a new notice (Admin only).
  _ida.Future<_izltpsgs.Notice> createNotice({
    required String title,
    required String description,
    required int categoryId,
    required DateTime publishedAt,
    DateTime? expiresAt,
    required bool isPublished,
    required bool isPinned,
  }) => caller.callServerEndpoint<_izltpsgs.Notice>(
    'notice',
    'createNotice',
    {
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'publishedAt': publishedAt,
      'expiresAt': expiresAt,
      'isPublished': isPublished,
      'isPinned': isPinned,
    },
  );

  /// Updates an existing notice (Admin only).
  _ida.Future<_izltpsgs.Notice> updateNotice({
    required int id,
    required String title,
    required String description,
    required int categoryId,
    required DateTime publishedAt,
    DateTime? expiresAt,
    required bool isPublished,
    required bool isPinned,
  }) => caller.callServerEndpoint<_izltpsgs.Notice>(
    'notice',
    'updateNotice',
    {
      'id': id,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'publishedAt': publishedAt,
      'expiresAt': expiresAt,
      'isPublished': isPublished,
      'isPinned': isPinned,
    },
  );

  /// Deletes a notice by [id] (Admin only).
  _ida.Future<bool> deleteNotice(int id) => caller.callServerEndpoint<bool>(
    'notice',
    'deleteNotice',
    {'id': id},
  );

  /// Toggles published status of a notice (Admin only).
  _ida.Future<_izltpsgs.Notice> togglePublish(
    int id,
    bool isPublished,
  ) => caller.callServerEndpoint<_izltpsgs.Notice>(
    'notice',
    'togglePublish',
    {
      'id': id,
      'isPublished': isPublished,
    },
  );

  /// Toggles pinned status of a notice (Admin only).
  _ida.Future<_izltpsgs.Notice> togglePin(
    int id,
    bool isPinned,
  ) => caller.callServerEndpoint<_izltpsgs.Notice>(
    'notice',
    'togglePin',
    {
      'id': id,
      'isPinned': isPinned,
    },
  );

  /// Returns dashboard summary counts.
  _ida.Future<Map<String, int>> getDashboardStats() =>
      caller.callServerEndpoint<Map<String, int>>(
        'notice',
        'getDashboardStats',
        {},
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_i2usm68o.Greeting> hello(String name) =>
      caller.callServerEndpoint<_i2usm68o.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointAuth auth = EndpointAuth(this);

  late final EndpointNotice notice = EndpointNotice(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'auth': auth,
    'notice': notice,
    'greeting': greeting,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
