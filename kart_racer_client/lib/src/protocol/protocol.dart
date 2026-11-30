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
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'race/player_input.dart' as _if6bvqye;
import 'race/player_snapshot.dart' as _ie64v758;
import 'race/protocol_mismatch.dart' as _in3c79lg;
import 'race/race_event.dart' as _iinkqq6x;
import 'race/race_event_type.dart' as _i3ge4qk3;
import 'race/race_snapshot.dart' as _idqjsngs;
import 'race/room_full.dart' as _ilyusoms;
import 'race/vec3.dart' as _idn4lfqq;
export 'greetings/greeting.dart';
export 'race/player_input.dart';
export 'race/player_snapshot.dart';
export 'race/protocol_mismatch.dart';
export 'race/race_event.dart';
export 'race/race_event_type.dart';
export 'race/race_snapshot.dart';
export 'race/room_full.dart';
export 'race/vec3.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_if6bvqye.PlayerInput>,
          _isc.getType<_ie64v758.PlayerSnapshot>,
          _isc.getType<_in3c79lg.ProtocolMismatch>,
          _isc.getType<_iinkqq6x.RaceEvent>,
          _isc.getType<_i3ge4qk3.RaceEventType>,
          _isc.getType<_idqjsngs.RaceSnapshot>,
          _isc.getType<_ilyusoms.RoomFull>,
          _isc.getType<_idn4lfqq.Vec3>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_if6bvqye.PlayerInput?>,
          _isc.getType<_ie64v758.PlayerSnapshot?>,
          _isc.getType<_in3c79lg.ProtocolMismatch?>,
          _isc.getType<_iinkqq6x.RaceEvent?>,
          _isc.getType<_i3ge4qk3.RaceEventType?>,
          _isc.getType<_idqjsngs.RaceSnapshot?>,
          _isc.getType<_ilyusoms.RoomFull?>,
          _isc.getType<_idn4lfqq.Vec3?>,
          _isc.getType<List<_ie64v758.PlayerSnapshot>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'PlayerInput',
          'PlayerSnapshot',
          'ProtocolMismatch',
          'RaceEvent',
          'RaceEventType',
          'RaceSnapshot',
          'RoomFull',
          'Vec3',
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
    if (t == _if6bvqye.PlayerInput) {
      return _if6bvqye.PlayerInput.fromJson(data) as T;
    }
    if (t == _ie64v758.PlayerSnapshot) {
      return _ie64v758.PlayerSnapshot.fromJson(data) as T;
    }
    if (t == _in3c79lg.ProtocolMismatch) {
      return _in3c79lg.ProtocolMismatch.fromJson(data) as T;
    }
    if (t == _iinkqq6x.RaceEvent) {
      return _iinkqq6x.RaceEvent.fromJson(data) as T;
    }
    if (t == _i3ge4qk3.RaceEventType) {
      return _i3ge4qk3.RaceEventType.fromJson(data) as T;
    }
    if (t == _idqjsngs.RaceSnapshot) {
      return _idqjsngs.RaceSnapshot.fromJson(data) as T;
    }
    if (t == _ilyusoms.RoomFull) {
      return _ilyusoms.RoomFull.fromJson(data) as T;
    }
    if (t == _idn4lfqq.Vec3) {
      return _idn4lfqq.Vec3.fromJson(data) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_if6bvqye.PlayerInput?>()) {
      return (data != null ? _if6bvqye.PlayerInput.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ie64v758.PlayerSnapshot?>()) {
      return (data != null ? _ie64v758.PlayerSnapshot.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_in3c79lg.ProtocolMismatch?>()) {
      return (data != null ? _in3c79lg.ProtocolMismatch.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iinkqq6x.RaceEvent?>()) {
      return (data != null ? _iinkqq6x.RaceEvent.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i3ge4qk3.RaceEventType?>()) {
      return (data != null ? _i3ge4qk3.RaceEventType.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_idqjsngs.RaceSnapshot?>()) {
      return (data != null ? _idqjsngs.RaceSnapshot.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilyusoms.RoomFull?>()) {
      return (data != null ? _ilyusoms.RoomFull.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_idn4lfqq.Vec3?>()) {
      return (data != null ? _idn4lfqq.Vec3.fromJson(data) : null) as T;
    }
    if (t == List<_ie64v758.PlayerSnapshot>) {
      return (data as List)
              .map((e) => deserialize<_ie64v758.PlayerSnapshot>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _if6bvqye.PlayerInput => 'PlayerInput',
      _ie64v758.PlayerSnapshot => 'PlayerSnapshot',
      _in3c79lg.ProtocolMismatch => 'ProtocolMismatch',
      _iinkqq6x.RaceEvent => 'RaceEvent',
      _i3ge4qk3.RaceEventType => 'RaceEventType',
      _idqjsngs.RaceSnapshot => 'RaceSnapshot',
      _ilyusoms.RoomFull => 'RoomFull',
      _idn4lfqq.Vec3 => 'Vec3',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('kart_racer.', '');
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _if6bvqye.PlayerInput():
        return 'PlayerInput';
      case _ie64v758.PlayerSnapshot():
        return 'PlayerSnapshot';
      case _in3c79lg.ProtocolMismatch():
        return 'ProtocolMismatch';
      case _iinkqq6x.RaceEvent():
        return 'RaceEvent';
      case _i3ge4qk3.RaceEventType():
        return 'RaceEventType';
      case _idqjsngs.RaceSnapshot():
        return 'RaceSnapshot';
      case _ilyusoms.RoomFull():
        return 'RoomFull';
      case _idn4lfqq.Vec3():
        return 'Vec3';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
    if (dataClassName == 'PlayerInput') {
      return deserialize<_if6bvqye.PlayerInput>(data['data']);
    }
    if (dataClassName == 'PlayerSnapshot') {
      return deserialize<_ie64v758.PlayerSnapshot>(data['data']);
    }
    if (dataClassName == 'ProtocolMismatch') {
      return deserialize<_in3c79lg.ProtocolMismatch>(data['data']);
    }
    if (dataClassName == 'RaceEvent') {
      return deserialize<_iinkqq6x.RaceEvent>(data['data']);
    }
    if (dataClassName == 'RaceEventType') {
      return deserialize<_i3ge4qk3.RaceEventType>(data['data']);
    }
    if (dataClassName == 'RaceSnapshot') {
      return deserialize<_idqjsngs.RaceSnapshot>(data['data']);
    }
    if (dataClassName == 'RoomFull') {
      return deserialize<_ilyusoms.RoomFull>(data['data']);
    }
    if (dataClassName == 'Vec3') {
      return deserialize<_idn4lfqq.Vec3>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('kart_racer', this);
    _iacc.Protocol().registerHostProtocol('kart_racer', this);
  }

  @override
  String getModuleName() => 'kart_racer';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
