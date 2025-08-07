// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'offline_storage_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OfflineSensorConfiguration {

 String get id; String get sensorId; Map<String, dynamic> get configuration; DateTime get timestamp; String get userId; SyncStatus get status; int get retryCount; DateTime? get lastRetryAt;
/// Create a copy of OfflineSensorConfiguration
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OfflineSensorConfigurationCopyWith<OfflineSensorConfiguration> get copyWith => _$OfflineSensorConfigurationCopyWithImpl<OfflineSensorConfiguration>(this as OfflineSensorConfiguration, _$identity);

  /// Serializes this OfflineSensorConfiguration to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OfflineSensorConfiguration&&(identical(other.id, id) || other.id == id)&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&const DeepCollectionEquality().equals(other.configuration, configuration)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.status, status) || other.status == status)&&(identical(other.retryCount, retryCount) || other.retryCount == retryCount)&&(identical(other.lastRetryAt, lastRetryAt) || other.lastRetryAt == lastRetryAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sensorId,const DeepCollectionEquality().hash(configuration),timestamp,userId,status,retryCount,lastRetryAt);

@override
String toString() {
  return 'OfflineSensorConfiguration(id: $id, sensorId: $sensorId, configuration: $configuration, timestamp: $timestamp, userId: $userId, status: $status, retryCount: $retryCount, lastRetryAt: $lastRetryAt)';
}


}

/// @nodoc
abstract mixin class $OfflineSensorConfigurationCopyWith<$Res>  {
  factory $OfflineSensorConfigurationCopyWith(OfflineSensorConfiguration value, $Res Function(OfflineSensorConfiguration) _then) = _$OfflineSensorConfigurationCopyWithImpl;
@useResult
$Res call({
 String id, String sensorId, Map<String, dynamic> configuration, DateTime timestamp, String userId, SyncStatus status, int retryCount, DateTime? lastRetryAt
});




}
/// @nodoc
class _$OfflineSensorConfigurationCopyWithImpl<$Res>
    implements $OfflineSensorConfigurationCopyWith<$Res> {
  _$OfflineSensorConfigurationCopyWithImpl(this._self, this._then);

  final OfflineSensorConfiguration _self;
  final $Res Function(OfflineSensorConfiguration) _then;

/// Create a copy of OfflineSensorConfiguration
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sensorId = null,Object? configuration = null,Object? timestamp = null,Object? userId = null,Object? status = null,Object? retryCount = null,Object? lastRetryAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,configuration: null == configuration ? _self.configuration : configuration // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SyncStatus,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,lastRetryAt: freezed == lastRetryAt ? _self.lastRetryAt : lastRetryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OfflineSensorConfiguration].
extension OfflineSensorConfigurationPatterns on OfflineSensorConfiguration {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OfflineSensorConfiguration value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OfflineSensorConfiguration() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OfflineSensorConfiguration value)  $default,){
final _that = this;
switch (_that) {
case _OfflineSensorConfiguration():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OfflineSensorConfiguration value)?  $default,){
final _that = this;
switch (_that) {
case _OfflineSensorConfiguration() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sensorId,  Map<String, dynamic> configuration,  DateTime timestamp,  String userId,  SyncStatus status,  int retryCount,  DateTime? lastRetryAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OfflineSensorConfiguration() when $default != null:
return $default(_that.id,_that.sensorId,_that.configuration,_that.timestamp,_that.userId,_that.status,_that.retryCount,_that.lastRetryAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sensorId,  Map<String, dynamic> configuration,  DateTime timestamp,  String userId,  SyncStatus status,  int retryCount,  DateTime? lastRetryAt)  $default,) {final _that = this;
switch (_that) {
case _OfflineSensorConfiguration():
return $default(_that.id,_that.sensorId,_that.configuration,_that.timestamp,_that.userId,_that.status,_that.retryCount,_that.lastRetryAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sensorId,  Map<String, dynamic> configuration,  DateTime timestamp,  String userId,  SyncStatus status,  int retryCount,  DateTime? lastRetryAt)?  $default,) {final _that = this;
switch (_that) {
case _OfflineSensorConfiguration() when $default != null:
return $default(_that.id,_that.sensorId,_that.configuration,_that.timestamp,_that.userId,_that.status,_that.retryCount,_that.lastRetryAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OfflineSensorConfiguration implements OfflineSensorConfiguration {
  const _OfflineSensorConfiguration({required this.id, required this.sensorId, required final  Map<String, dynamic> configuration, required this.timestamp, required this.userId, this.status = SyncStatus.pending, this.retryCount = 0, this.lastRetryAt}): _configuration = configuration;
  factory _OfflineSensorConfiguration.fromJson(Map<String, dynamic> json) => _$OfflineSensorConfigurationFromJson(json);

@override final  String id;
@override final  String sensorId;
 final  Map<String, dynamic> _configuration;
@override Map<String, dynamic> get configuration {
  if (_configuration is EqualUnmodifiableMapView) return _configuration;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_configuration);
}

@override final  DateTime timestamp;
@override final  String userId;
@override@JsonKey() final  SyncStatus status;
@override@JsonKey() final  int retryCount;
@override final  DateTime? lastRetryAt;

/// Create a copy of OfflineSensorConfiguration
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OfflineSensorConfigurationCopyWith<_OfflineSensorConfiguration> get copyWith => __$OfflineSensorConfigurationCopyWithImpl<_OfflineSensorConfiguration>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OfflineSensorConfigurationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OfflineSensorConfiguration&&(identical(other.id, id) || other.id == id)&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&const DeepCollectionEquality().equals(other._configuration, _configuration)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.status, status) || other.status == status)&&(identical(other.retryCount, retryCount) || other.retryCount == retryCount)&&(identical(other.lastRetryAt, lastRetryAt) || other.lastRetryAt == lastRetryAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sensorId,const DeepCollectionEquality().hash(_configuration),timestamp,userId,status,retryCount,lastRetryAt);

@override
String toString() {
  return 'OfflineSensorConfiguration(id: $id, sensorId: $sensorId, configuration: $configuration, timestamp: $timestamp, userId: $userId, status: $status, retryCount: $retryCount, lastRetryAt: $lastRetryAt)';
}


}

/// @nodoc
abstract mixin class _$OfflineSensorConfigurationCopyWith<$Res> implements $OfflineSensorConfigurationCopyWith<$Res> {
  factory _$OfflineSensorConfigurationCopyWith(_OfflineSensorConfiguration value, $Res Function(_OfflineSensorConfiguration) _then) = __$OfflineSensorConfigurationCopyWithImpl;
@override @useResult
$Res call({
 String id, String sensorId, Map<String, dynamic> configuration, DateTime timestamp, String userId, SyncStatus status, int retryCount, DateTime? lastRetryAt
});




}
/// @nodoc
class __$OfflineSensorConfigurationCopyWithImpl<$Res>
    implements _$OfflineSensorConfigurationCopyWith<$Res> {
  __$OfflineSensorConfigurationCopyWithImpl(this._self, this._then);

  final _OfflineSensorConfiguration _self;
  final $Res Function(_OfflineSensorConfiguration) _then;

/// Create a copy of OfflineSensorConfiguration
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sensorId = null,Object? configuration = null,Object? timestamp = null,Object? userId = null,Object? status = null,Object? retryCount = null,Object? lastRetryAt = freezed,}) {
  return _then(_OfflineSensorConfiguration(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,configuration: null == configuration ? _self._configuration : configuration // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SyncStatus,retryCount: null == retryCount ? _self.retryCount : retryCount // ignore: cast_nullable_to_non_nullable
as int,lastRetryAt: freezed == lastRetryAt ? _self.lastRetryAt : lastRetryAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
