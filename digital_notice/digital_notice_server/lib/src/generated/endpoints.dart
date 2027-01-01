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
import 'package:serverpod/serverpod.dart' as _is;
import '../endpoints/auth_endpoint.dart' as _iyggisn2;
import '../endpoints/notice_endpoint.dart' as _iaw8zfqb;
import '../greetings/greeting_endpoint.dart' as _il624ik7;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'auth': _iyggisn2.AuthEndpoint()
        ..initialize(
          server,
          'auth',
          null,
        ),
      'notice': _iaw8zfqb.NoticeEndpoint()
        ..initialize(
          server,
          'notice',
          null,
        ),
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['auth'] = _is.EndpointConnector(
      name: 'auth',
      endpoint: endpoints['auth']!,
      methodConnectors: {
        'register': _is.MethodConnector(
          name: 'register',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _iyggisn2.AuthEndpoint).register(
                session,
                name: params['name'],
                email: params['email'],
                password: params['password'],
              ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _iyggisn2.AuthEndpoint).login(
                session,
                email: params['email'],
                password: params['password'],
              ),
        ),
        'logout': _is.MethodConnector(
          name: 'logout',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _iyggisn2.AuthEndpoint).logout(session),
        ),
        'getProfile': _is.MethodConnector(
          name: 'getProfile',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _iyggisn2.AuthEndpoint)
                  .getProfile(session),
        ),
        'updateProfile': _is.MethodConnector(
          name: 'updateProfile',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _iyggisn2.AuthEndpoint).updateProfile(
                    session,
                    name: params['name'],
                  ),
        ),
      },
    );
    connectors['notice'] = _is.EndpointConnector(
      name: 'notice',
      endpoint: endpoints['notice']!,
      methodConnectors: {
        'getCategories': _is.MethodConnector(
          name: 'getCategories',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint)
                  .getCategories(session),
        ),
        'createCategory': _is.MethodConnector(
          name: 'createCategory',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'description': _is.ParameterDescription(
              name: 'description',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint)
                  .createCategory(
                    session,
                    name: params['name'],
                    description: params['description'],
                  ),
        ),
        'getNotices': _is.MethodConnector(
          name: 'getNotices',
          params: {
            'search': _is.ParameterDescription(
              name: 'search',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'categoryId': _is.ParameterDescription(
              name: 'categoryId',
              type: _is.getType<int?>(),
              nullable: true,
            ),
            'pinnedOnly': _is.ParameterDescription(
              name: 'pinnedOnly',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'includeUnpublished': _is.ParameterDescription(
              name: 'includeUnpublished',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint).getNotices(
                    session,
                    search: params['search'],
                    categoryId: params['categoryId'],
                    pinnedOnly: params['pinnedOnly'],
                    includeUnpublished: params['includeUnpublished'],
                  ),
        ),
        'getNoticeById': _is.MethodConnector(
          name: 'getNoticeById',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint)
                  .getNoticeById(
                    session,
                    params['id'],
                  ),
        ),
        'createNotice': _is.MethodConnector(
          name: 'createNotice',
          params: {
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'description': _is.ParameterDescription(
              name: 'description',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'categoryId': _is.ParameterDescription(
              name: 'categoryId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'publishedAt': _is.ParameterDescription(
              name: 'publishedAt',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
            'expiresAt': _is.ParameterDescription(
              name: 'expiresAt',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
            'isPublished': _is.ParameterDescription(
              name: 'isPublished',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'isPinned': _is.ParameterDescription(
              name: 'isPinned',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint)
                  .createNotice(
                    session,
                    title: params['title'],
                    description: params['description'],
                    categoryId: params['categoryId'],
                    publishedAt: params['publishedAt'],
                    expiresAt: params['expiresAt'],
                    isPublished: params['isPublished'],
                    isPinned: params['isPinned'],
                  ),
        ),
        'updateNotice': _is.MethodConnector(
          name: 'updateNotice',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'title': _is.ParameterDescription(
              name: 'title',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'description': _is.ParameterDescription(
              name: 'description',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'categoryId': _is.ParameterDescription(
              name: 'categoryId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'publishedAt': _is.ParameterDescription(
              name: 'publishedAt',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
            'expiresAt': _is.ParameterDescription(
              name: 'expiresAt',
              type: _is.getType<DateTime?>(),
              nullable: true,
            ),
            'isPublished': _is.ParameterDescription(
              name: 'isPublished',
              type: _is.getType<bool>(),
              nullable: false,
            ),
            'isPinned': _is.ParameterDescription(
              name: 'isPinned',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint)
                  .updateNotice(
                    session,
                    id: params['id'],
                    title: params['title'],
                    description: params['description'],
                    categoryId: params['categoryId'],
                    publishedAt: params['publishedAt'],
                    expiresAt: params['expiresAt'],
                    isPublished: params['isPublished'],
                    isPinned: params['isPinned'],
                  ),
        ),
        'deleteNotice': _is.MethodConnector(
          name: 'deleteNotice',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint)
                  .deleteNotice(
                    session,
                    params['id'],
                  ),
        ),
        'togglePublish': _is.MethodConnector(
          name: 'togglePublish',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'isPublished': _is.ParameterDescription(
              name: 'isPublished',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint)
                  .togglePublish(
                    session,
                    params['id'],
                    params['isPublished'],
                  ),
        ),
        'togglePin': _is.MethodConnector(
          name: 'togglePin',
          params: {
            'id': _is.ParameterDescription(
              name: 'id',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'isPinned': _is.ParameterDescription(
              name: 'isPinned',
              type: _is.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint).togglePin(
                    session,
                    params['id'],
                    params['isPinned'],
                  ),
        ),
        'getDashboardStats': _is.MethodConnector(
          name: 'getDashboardStats',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notice'] as _iaw8zfqb.NoticeEndpoint)
                  .getDashboardStats(session),
        ),
      },
    );
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
  }
}
