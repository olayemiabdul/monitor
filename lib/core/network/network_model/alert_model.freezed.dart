// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alert_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AlertData {

 String get id; String get sensorId; String get message; DateTime get timestamp; bool get acknowledged;
/// Create a copy of AlertData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertDataCopyWith<AlertData> get copyWith => _$AlertDataCopyWithImpl<AlertData>(this as AlertData, _$identity);

  /// Serializes this AlertData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertData&&(identical(other.id, id) || other.id == id)&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&(identical(other.message, message) || other.message == message)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.acknowledged, acknowledged) || other.acknowledged == acknowledged));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sensorId,message,timestamp,acknowledged);

@override
String toString() {
  return 'AlertData(id: $id, sensorId: $sensorId, message: $message, timestamp: $timestamp, acknowledged: $acknowledged)';
}


}

/// @nodoc
abstract mixin class $AlertDataCopyWith<$Res>  {
  factory $AlertDataCopyWith(AlertData value, $Res Function(AlertData) _then) = _$AlertDataCopyWithImpl;
@useResult
$Res call({
 String id, String sensorId, String message, DateTime timestamp, bool acknowledged
});




}
/// @nodoc
class _$AlertDataCopyWithImpl<$Res>
    implements $AlertDataCopyWith<$Res> {
  _$AlertDataCopyWithImpl(this._self, this._then);

  final AlertData _self;
  final $Res Function(AlertData) _then;

/// Create a copy of AlertData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sensorId = null,Object? message = null,Object? timestamp = null,Object? acknowledged = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,acknowledged: null == acknowledged ? _self.acknowledged : acknowledged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AlertData].
extension AlertDataPatterns on AlertData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertData value)  $default,){
final _that = this;
switch (_that) {
case _AlertData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertData value)?  $default,){
final _that = this;
switch (_that) {
case _AlertData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sensorId,  String message,  DateTime timestamp,  bool acknowledged)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertData() when $default != null:
return $default(_that.id,_that.sensorId,_that.message,_that.timestamp,_that.acknowledged);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sensorId,  String message,  DateTime timestamp,  bool acknowledged)  $default,) {final _that = this;
switch (_that) {
case _AlertData():
return $default(_that.id,_that.sensorId,_that.message,_that.timestamp,_that.acknowledged);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sensorId,  String message,  DateTime timestamp,  bool acknowledged)?  $default,) {final _that = this;
switch (_that) {
case _AlertData() when $default != null:
return $default(_that.id,_that.sensorId,_that.message,_that.timestamp,_that.acknowledged);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AlertData implements AlertData {
  const _AlertData({required this.id, required this.sensorId, required this.message, required this.timestamp, this.acknowledged = false});
  factory _AlertData.fromJson(Map<String, dynamic> json) => _$AlertDataFromJson(json);

@override final  String id;
@override final  String sensorId;
@override final  String message;
@override final  DateTime timestamp;
@override@JsonKey() final  bool acknowledged;

/// Create a copy of AlertData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertDataCopyWith<_AlertData> get copyWith => __$AlertDataCopyWithImpl<_AlertData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlertDataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertData&&(identical(other.id, id) || other.id == id)&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&(identical(other.message, message) || other.message == message)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.acknowledged, acknowledged) || other.acknowledged == acknowledged));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sensorId,message,timestamp,acknowledged);

@override
String toString() {
  return 'AlertData(id: $id, sensorId: $sensorId, message: $message, timestamp: $timestamp, acknowledged: $acknowledged)';
}


}

/// @nodoc
abstract mixin class _$AlertDataCopyWith<$Res> implements $AlertDataCopyWith<$Res> {
  factory _$AlertDataCopyWith(_AlertData value, $Res Function(_AlertData) _then) = __$AlertDataCopyWithImpl;
@override @useResult
$Res call({
 String id, String sensorId, String message, DateTime timestamp, bool acknowledged
});




}
/// @nodoc
class __$AlertDataCopyWithImpl<$Res>
    implements _$AlertDataCopyWith<$Res> {
  __$AlertDataCopyWithImpl(this._self, this._then);

  final _AlertData _self;
  final $Res Function(_AlertData) _then;

/// Create a copy of AlertData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sensorId = null,Object? message = null,Object? timestamp = null,Object? acknowledged = null,}) {
  return _then(_AlertData(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,acknowledged: null == acknowledged ? _self.acknowledged : acknowledged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
