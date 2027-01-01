/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:digital_notice_client/src/protocol/notice.dart' as _izltpsgs;
import 'package:digital_notice_client/src/protocol/notice_category.dart'
    as _i61s5s3v;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'notice.dart' as _i8bpb14y;
import 'notice_category.dart' as _i9btff6x;
import 'user_profile.dart' as _ir2mn8w1;
export 'greetings/greeting.dart';
export 'notice.dart';
export 'notice_category.dart';
export 'user_profile.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_i8bpb14y.Notice>,
          _isc.getType<_i9btff6x.NoticeCategory>,
          _isc.getType<_ir2mn8w1.UserProfile>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_i8bpb14y.Notice?>,
          _isc.getType<_i9btff6x.NoticeCategory?>,
          _isc.getType<_ir2mn8w1.UserProfile?>,
          _isc.getType<Map<String, String>>,
          _isc.getType<List<_i61s5s3v.NoticeCategory>>,
          _isc.getType<List<_izltpsgs.Notice>>,
          _isc.getType<Map<String, int>>,
        ],
        modules: const [],
        classNames: const [
          'Greeting',
          'Notice',
          'NoticeCategory',
          'UserProfile',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _i8bpb14y.Notice) {
      return _i8bpb14y.Notice.fromJson(data) as T;
    }
    if (t == _i9btff6x.NoticeCategory) {
      return _i9btff6x.NoticeCategory.fromJson(data) as T;
    }
    if (t == _ir2mn8w1.UserProfile) {
      return _ir2mn8w1.UserProfile.fromJson(data) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i8bpb14y.Notice?>()) {
      return (data != null ? _i8bpb14y.Notice.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i9btff6x.NoticeCategory?>()) {
      return (data != null ? _i9btff6x.NoticeCategory.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ir2mn8w1.UserProfile?>()) {
      return (data != null ? _ir2mn8w1.UserProfile.fromJson(data) : null) as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_i61s5s3v.NoticeCategory>) {
      return (data as List)
              .map((e) => deserialize<_i61s5s3v.NoticeCategory>(e))
              .toList()
          as T;
    }
    if (t == List<_izltpsgs.Notice>) {
      return (data as List)
              .map((e) => deserialize<_izltpsgs.Notice>(e))
              .toList()
          as T;
    }
    if (t == Map<String, int>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<int>(v)),
          )
          as T;
    }
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _i8bpb14y.Notice => 'Notice',
      _i9btff6x.NoticeCategory => 'NoticeCategory',
      _ir2mn8w1.UserProfile => 'UserProfile',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'digital_notice.',
        '',
      );
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _i8bpb14y.Notice():
        return 'Notice';
      case _i9btff6x.NoticeCategory():
        return 'NoticeCategory';
      case _ir2mn8w1.UserProfile():
        return 'UserProfile';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'Notice') {
      return deserialize<_i8bpb14y.Notice>(data['data']);
    }
    if (dataClassName == 'NoticeCategory') {
      return deserialize<_i9btff6x.NoticeCategory>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_ir2mn8w1.UserProfile>(data['data']);
    }
    return super.deserializeByClassName(data);
  }

  @override
  String getModuleName() => 'digital_notice';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
