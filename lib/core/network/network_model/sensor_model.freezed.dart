// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sensor_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SensorReading {

 String get sensorId; String get sensorType; double get gasLevel; String get unit; DateTime get timestamp; SensorStatus get status; double? get latitude; double? get longitude; Map<String, dynamic>? get metadata; bool get isCalibrated; double? get calibrationOffset; String? get location; double? get temperature; double? get humidity; double? get pressure;
/// Create a copy of SensorReading
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SensorReadingCopyWith<SensorReading> get copyWith => _$SensorReadingCopyWithImpl<SensorReading>(this as SensorReading, _$identity);

  /// Serializes this SensorReading to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SensorReading&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&(identical(other.sensorType, sensorType) || other.sensorType == sensorType)&&(identical(other.gasLevel, gasLevel) || other.gasLevel == gasLevel)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.status, status) || other.status == status)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&const DeepCollectionEquality().equals(other.metadata, metadata)&&(identical(other.isCalibrated, isCalibrated) || other.isCalibrated == isCalibrated)&&(identical(other.calibrationOffset, calibrationOffset) || other.calibrationOffset == calibrationOffset)&&(identical(other.location, location) || other.location == location)&&(identical(other.temperature, temperature) || other.temperature == temperature)&&(identical(other.humidity, humidity) || other.humidity == humidity)&&(identical(other.pressure, pressure) || other.pressure == pressure));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sensorId,sensorType,gasLevel,unit,timestamp,status,latitude,longitude,const DeepCollectionEquality().hash(metadata),isCalibrated,calibrationOffset,location,temperature,humidity,pressure);

@override
String toString() {
  return 'SensorReading(sensorId: $sensorId, sensorType: $sensorType, gasLevel: $gasLevel, unit: $unit, timestamp: $timestamp, status: $status, latitude: $latitude, longitude: $longitude, metadata: $metadata, isCalibrated: $isCalibrated, calibrationOffset: $calibrationOffset, location: $location, temperature: $temperature, humidity: $humidity, pressure: $pressure)';
}


}

/// @nodoc
abstract mixin class $SensorReadingCopyWith<$Res>  {
  factory $SensorReadingCopyWith(SensorReading value, $Res Function(SensorReading) _then) = _$SensorReadingCopyWithImpl;
@useResult
$Res call({
 String sensorId, String sensorType, double gasLevel, String unit, DateTime timestamp, SensorStatus status, double? latitude, double? longitude, Map<String, dynamic>? metadata, bool isCalibrated, double? calibrationOffset, String? location, double? temperature, double? humidity, double? pressure
});




}
/// @nodoc
class _$SensorReadingCopyWithImpl<$Res>
    implements $SensorReadingCopyWith<$Res> {
  _$SensorReadingCopyWithImpl(this._self, this._then);

  final SensorReading _self;
  final $Res Function(SensorReading) _then;

/// Create a copy of SensorReading
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sensorId = null,Object? sensorType = null,Object? gasLevel = null,Object? unit = null,Object? timestamp = null,Object? status = null,Object? latitude = freezed,Object? longitude = freezed,Object? metadata = freezed,Object? isCalibrated = null,Object? calibrationOffset = freezed,Object? location = freezed,Object? temperature = freezed,Object? humidity = freezed,Object? pressure = freezed,}) {
  return _then(_self.copyWith(
sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,sensorType: null == sensorType ? _self.sensorType : sensorType // ignore: cast_nullable_to_non_nullable
as String,gasLevel: null == gasLevel ? _self.gasLevel : gasLevel // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SensorStatus,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,metadata: freezed == metadata ? _self.metadata : metadata // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,isCalibrated: null == isCalibrated ? _self.isCalibrated : isCalibrated // ignore: cast_nullable_to_non_nullable
as bool,calibrationOffset: freezed == calibrationOffset ? _self.calibrationOffset : calibrationOffset // ignore: cast_nullable_to_non_nullable
as double?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,temperature: freezed == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double?,humidity: freezed == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as double?,pressure: freezed == pressure ? _self.pressure : pressure // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [SensorReading].
extension SensorReadingPatterns on SensorReading {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SensorReading value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SensorReading() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SensorReading value)  $default,){
final _that = this;
switch (_that) {
case _SensorReading():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SensorReading value)?  $default,){
final _that = this;
switch (_that) {
case _SensorReading() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sensorId,  String sensorType,  double gasLevel,  String unit,  DateTime timestamp,  SensorStatus status,  double? latitude,  double? longitude,  Map<String, dynamic>? metadata,  bool isCalibrated,  double? calibrationOffset,  String? location,  double? temperature,  double? humidity,  double? pressure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SensorReading() when $default != null:
return $default(_that.sensorId,_that.sensorType,_that.gasLevel,_that.unit,_that.timestamp,_that.status,_that.latitude,_that.longitude,_that.metadata,_that.isCalibrated,_that.calibrationOffset,_that.location,_that.temperature,_that.humidity,_that.pressure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sensorId,  String sensorType,  double gasLevel,  String unit,  DateTime timestamp,  SensorStatus status,  double? latitude,  double? longitude,  Map<String, dynamic>? metadata,  bool isCalibrated,  double? calibrationOffset,  String? location,  double? temperature,  double? humidity,  double? pressure)  $default,) {final _that = this;
switch (_that) {
case _SensorReading():
return $default(_that.sensorId,_that.sensorType,_that.gasLevel,_that.unit,_that.timestamp,_that.status,_that.latitude,_that.longitude,_that.metadata,_that.isCalibrated,_that.calibrationOffset,_that.location,_that.temperature,_that.humidity,_that.pressure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sensorId,  String sensorType,  double gasLevel,  String unit,  DateTime timestamp,  SensorStatus status,  double? latitude,  double? longitude,  Map<String, dynamic>? metadata,  bool isCalibrated,  double? calibrationOffset,  String? location,  double? temperature,  double? humidity,  double? pressure)?  $default,) {final _that = this;
switch (_that) {
case _SensorReading() when $default != null:
return $default(_that.sensorId,_that.sensorType,_that.gasLevel,_that.unit,_that.timestamp,_that.status,_that.latitude,_that.longitude,_that.metadata,_that.isCalibrated,_that.calibrationOffset,_that.location,_that.temperature,_that.humidity,_that.pressure);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SensorReading implements SensorReading {
  const _SensorReading({required this.sensorId, required this.sensorType, required this.gasLevel, required this.unit, required this.timestamp, required this.status, required this.latitude, required this.longitude, final  Map<String, dynamic>? metadata, this.isCalibrated = false, this.calibrationOffset, this.location, this.temperature, this.humidity, this.pressure}): _metadata = metadata;
  factory _SensorReading.fromJson(Map<String, dynamic> json) => _$SensorReadingFromJson(json);

@override final  String sensorId;
@override final  String sensorType;
@override final  double gasLevel;
@override final  String unit;
@override final  DateTime timestamp;
@override final  SensorStatus status;
@override final  double? latitude;
@override final  double? longitude;
 final  Map<String, dynamic>? _metadata;
@override Map<String, dynamic>? get metadata {
  final value = _metadata;
  if (value == null) return null;
  if (_metadata is EqualUnmodifiableMapView) return _metadata;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey() final  bool isCalibrated;
@override final  double? calibrationOffset;
@override final  String? location;
@override final  double? temperature;
@override final  double? humidity;
@override final  double? pressure;

/// Create a copy of SensorReading
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SensorReadingCopyWith<_SensorReading> get copyWith => __$SensorReadingCopyWithImpl<_SensorReading>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SensorReadingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SensorReading&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&(identical(other.sensorType, sensorType) || other.sensorType == sensorType)&&(identical(other.gasLevel, gasLevel) || other.gasLevel == gasLevel)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.status, status) || other.status == status)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&const DeepCollectionEquality().equals(other._metadata, _metadata)&&(identical(other.isCalibrated, isCalibrated) || other.isCalibrated == isCalibrated)&&(identical(other.calibrationOffset, calibrationOffset) || other.calibrationOffset == calibrationOffset)&&(identical(other.location, location) || other.location == location)&&(identical(other.temperature, temperature) || other.temperature == temperature)&&(identical(other.humidity, humidity) || other.humidity == humidity)&&(identical(other.pressure, pressure) || other.pressure == pressure));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sensorId,sensorType,gasLevel,unit,timestamp,status,latitude,longitude,const DeepCollectionEquality().hash(_metadata),isCalibrated,calibrationOffset,location,temperature,humidity,pressure);

@override
String toString() {
  return 'SensorReading(sensorId: $sensorId, sensorType: $sensorType, gasLevel: $gasLevel, unit: $unit, timestamp: $timestamp, status: $status, latitude: $latitude, longitude: $longitude, metadata: $metadata, isCalibrated: $isCalibrated, calibrationOffset: $calibrationOffset, location: $location, temperature: $temperature, humidity: $humidity, pressure: $pressure)';
}


}

/// @nodoc
abstract mixin class _$SensorReadingCopyWith<$Res> implements $SensorReadingCopyWith<$Res> {
  factory _$SensorReadingCopyWith(_SensorReading value, $Res Function(_SensorReading) _then) = __$SensorReadingCopyWithImpl;
@override @useResult
$Res call({
 String sensorId, String sensorType, double gasLevel, String unit, DateTime timestamp, SensorStatus status, double? latitude, double? longitude, Map<String, dynamic>? metadata, bool isCalibrated, double? calibrationOffset, String? location, double? temperature, double? humidity, double? pressure
});




}
/// @nodoc
class __$SensorReadingCopyWithImpl<$Res>
    implements _$SensorReadingCopyWith<$Res> {
  __$SensorReadingCopyWithImpl(this._self, this._then);

  final _SensorReading _self;
  final $Res Function(_SensorReading) _then;

/// Create a copy of SensorReading
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sensorId = null,Object? sensorType = null,Object? gasLevel = null,Object? unit = null,Object? timestamp = null,Object? status = null,Object? latitude = freezed,Object? longitude = freezed,Object? metadata = freezed,Object? isCalibrated = null,Object? calibrationOffset = freezed,Object? location = freezed,Object? temperature = freezed,Object? humidity = freezed,Object? pressure = freezed,}) {
  return _then(_SensorReading(
sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,sensorType: null == sensorType ? _self.sensorType : sensorType // ignore: cast_nullable_to_non_nullable
as String,gasLevel: null == gasLevel ? _self.gasLevel : gasLevel // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SensorStatus,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,metadata: freezed == metadata ? _self._metadata : metadata // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,isCalibrated: null == isCalibrated ? _self.isCalibrated : isCalibrated // ignore: cast_nullable_to_non_nullable
as bool,calibrationOffset: freezed == calibrationOffset ? _self.calibrationOffset : calibrationOffset // ignore: cast_nullable_to_non_nullable
as double?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,temperature: freezed == temperature ? _self.temperature : temperature // ignore: cast_nullable_to_non_nullable
as double?,humidity: freezed == humidity ? _self.humidity : humidity // ignore: cast_nullable_to_non_nullable
as double?,pressure: freezed == pressure ? _self.pressure : pressure // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$SensorConfiguration {

 String get sensorId; String get name; SensorType get type; String get location; Map<String, ThresholdConfig> get thresholds; double get latitude; double get longitude; bool get isActive; DateTime get lastCalibration; DateTime? get nextCalibrationDue; String? get description; Map<String, dynamic>? get settings; int get reportingInterval;// seconds
 bool get alertEnabled;
/// Create a copy of SensorConfiguration
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SensorConfigurationCopyWith<SensorConfiguration> get copyWith => _$SensorConfigurationCopyWithImpl<SensorConfiguration>(this as SensorConfiguration, _$identity);

  /// Serializes this SensorConfiguration to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SensorConfiguration&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.location, location) || other.location == location)&&const DeepCollectionEquality().equals(other.thresholds, thresholds)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.lastCalibration, lastCalibration) || other.lastCalibration == lastCalibration)&&(identical(other.nextCalibrationDue, nextCalibrationDue) || other.nextCalibrationDue == nextCalibrationDue)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.settings, settings)&&(identical(other.reportingInterval, reportingInterval) || other.reportingInterval == reportingInterval)&&(identical(other.alertEnabled, alertEnabled) || other.alertEnabled == alertEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sensorId,name,type,location,const DeepCollectionEquality().hash(thresholds),latitude,longitude,isActive,lastCalibration,nextCalibrationDue,description,const DeepCollectionEquality().hash(settings),reportingInterval,alertEnabled);

@override
String toString() {
  return 'SensorConfiguration(sensorId: $sensorId, name: $name, type: $type, location: $location, thresholds: $thresholds, latitude: $latitude, longitude: $longitude, isActive: $isActive, lastCalibration: $lastCalibration, nextCalibrationDue: $nextCalibrationDue, description: $description, settings: $settings, reportingInterval: $reportingInterval, alertEnabled: $alertEnabled)';
}


}

/// @nodoc
abstract mixin class $SensorConfigurationCopyWith<$Res>  {
  factory $SensorConfigurationCopyWith(SensorConfiguration value, $Res Function(SensorConfiguration) _then) = _$SensorConfigurationCopyWithImpl;
@useResult
$Res call({
 String sensorId, String name, SensorType type, String location, Map<String, ThresholdConfig> thresholds, double latitude, double longitude, bool isActive, DateTime lastCalibration, DateTime? nextCalibrationDue, String? description, Map<String, dynamic>? settings, int reportingInterval, bool alertEnabled
});




}
/// @nodoc
class _$SensorConfigurationCopyWithImpl<$Res>
    implements $SensorConfigurationCopyWith<$Res> {
  _$SensorConfigurationCopyWithImpl(this._self, this._then);

  final SensorConfiguration _self;
  final $Res Function(SensorConfiguration) _then;

/// Create a copy of SensorConfiguration
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sensorId = null,Object? name = null,Object? type = null,Object? location = null,Object? thresholds = null,Object? latitude = null,Object? longitude = null,Object? isActive = null,Object? lastCalibration = null,Object? nextCalibrationDue = freezed,Object? description = freezed,Object? settings = freezed,Object? reportingInterval = null,Object? alertEnabled = null,}) {
  return _then(_self.copyWith(
sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SensorType,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,thresholds: null == thresholds ? _self.thresholds : thresholds // ignore: cast_nullable_to_non_nullable
as Map<String, ThresholdConfig>,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,lastCalibration: null == lastCalibration ? _self.lastCalibration : lastCalibration // ignore: cast_nullable_to_non_nullable
as DateTime,nextCalibrationDue: freezed == nextCalibrationDue ? _self.nextCalibrationDue : nextCalibrationDue // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,settings: freezed == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,reportingInterval: null == reportingInterval ? _self.reportingInterval : reportingInterval // ignore: cast_nullable_to_non_nullable
as int,alertEnabled: null == alertEnabled ? _self.alertEnabled : alertEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SensorConfiguration].
extension SensorConfigurationPatterns on SensorConfiguration {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SensorConfiguration value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SensorConfiguration() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SensorConfiguration value)  $default,){
final _that = this;
switch (_that) {
case _SensorConfiguration():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SensorConfiguration value)?  $default,){
final _that = this;
switch (_that) {
case _SensorConfiguration() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sensorId,  String name,  SensorType type,  String location,  Map<String, ThresholdConfig> thresholds,  double latitude,  double longitude,  bool isActive,  DateTime lastCalibration,  DateTime? nextCalibrationDue,  String? description,  Map<String, dynamic>? settings,  int reportingInterval,  bool alertEnabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SensorConfiguration() when $default != null:
return $default(_that.sensorId,_that.name,_that.type,_that.location,_that.thresholds,_that.latitude,_that.longitude,_that.isActive,_that.lastCalibration,_that.nextCalibrationDue,_that.description,_that.settings,_that.reportingInterval,_that.alertEnabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sensorId,  String name,  SensorType type,  String location,  Map<String, ThresholdConfig> thresholds,  double latitude,  double longitude,  bool isActive,  DateTime lastCalibration,  DateTime? nextCalibrationDue,  String? description,  Map<String, dynamic>? settings,  int reportingInterval,  bool alertEnabled)  $default,) {final _that = this;
switch (_that) {
case _SensorConfiguration():
return $default(_that.sensorId,_that.name,_that.type,_that.location,_that.thresholds,_that.latitude,_that.longitude,_that.isActive,_that.lastCalibration,_that.nextCalibrationDue,_that.description,_that.settings,_that.reportingInterval,_that.alertEnabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sensorId,  String name,  SensorType type,  String location,  Map<String, ThresholdConfig> thresholds,  double latitude,  double longitude,  bool isActive,  DateTime lastCalibration,  DateTime? nextCalibrationDue,  String? description,  Map<String, dynamic>? settings,  int reportingInterval,  bool alertEnabled)?  $default,) {final _that = this;
switch (_that) {
case _SensorConfiguration() when $default != null:
return $default(_that.sensorId,_that.name,_that.type,_that.location,_that.thresholds,_that.latitude,_that.longitude,_that.isActive,_that.lastCalibration,_that.nextCalibrationDue,_that.description,_that.settings,_that.reportingInterval,_that.alertEnabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SensorConfiguration implements SensorConfiguration {
  const _SensorConfiguration({required this.sensorId, required this.name, required this.type, required this.location, required final  Map<String, ThresholdConfig> thresholds, required this.latitude, required this.longitude, required this.isActive, required this.lastCalibration, this.nextCalibrationDue, this.description, final  Map<String, dynamic>? settings, this.reportingInterval = 60, this.alertEnabled = true}): _thresholds = thresholds,_settings = settings;
  factory _SensorConfiguration.fromJson(Map<String, dynamic> json) => _$SensorConfigurationFromJson(json);

@override final  String sensorId;
@override final  String name;
@override final  SensorType type;
@override final  String location;
 final  Map<String, ThresholdConfig> _thresholds;
@override Map<String, ThresholdConfig> get thresholds {
  if (_thresholds is EqualUnmodifiableMapView) return _thresholds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_thresholds);
}

@override final  double latitude;
@override final  double longitude;
@override final  bool isActive;
@override final  DateTime lastCalibration;
@override final  DateTime? nextCalibrationDue;
@override final  String? description;
 final  Map<String, dynamic>? _settings;
@override Map<String, dynamic>? get settings {
  final value = _settings;
  if (value == null) return null;
  if (_settings is EqualUnmodifiableMapView) return _settings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override@JsonKey() final  int reportingInterval;
// seconds
@override@JsonKey() final  bool alertEnabled;

/// Create a copy of SensorConfiguration
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SensorConfigurationCopyWith<_SensorConfiguration> get copyWith => __$SensorConfigurationCopyWithImpl<_SensorConfiguration>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SensorConfigurationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SensorConfiguration&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.location, location) || other.location == location)&&const DeepCollectionEquality().equals(other._thresholds, _thresholds)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.lastCalibration, lastCalibration) || other.lastCalibration == lastCalibration)&&(identical(other.nextCalibrationDue, nextCalibrationDue) || other.nextCalibrationDue == nextCalibrationDue)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other._settings, _settings)&&(identical(other.reportingInterval, reportingInterval) || other.reportingInterval == reportingInterval)&&(identical(other.alertEnabled, alertEnabled) || other.alertEnabled == alertEnabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sensorId,name,type,location,const DeepCollectionEquality().hash(_thresholds),latitude,longitude,isActive,lastCalibration,nextCalibrationDue,description,const DeepCollectionEquality().hash(_settings),reportingInterval,alertEnabled);

@override
String toString() {
  return 'SensorConfiguration(sensorId: $sensorId, name: $name, type: $type, location: $location, thresholds: $thresholds, latitude: $latitude, longitude: $longitude, isActive: $isActive, lastCalibration: $lastCalibration, nextCalibrationDue: $nextCalibrationDue, description: $description, settings: $settings, reportingInterval: $reportingInterval, alertEnabled: $alertEnabled)';
}


}

/// @nodoc
abstract mixin class _$SensorConfigurationCopyWith<$Res> implements $SensorConfigurationCopyWith<$Res> {
  factory _$SensorConfigurationCopyWith(_SensorConfiguration value, $Res Function(_SensorConfiguration) _then) = __$SensorConfigurationCopyWithImpl;
@override @useResult
$Res call({
 String sensorId, String name, SensorType type, String location, Map<String, ThresholdConfig> thresholds, double latitude, double longitude, bool isActive, DateTime lastCalibration, DateTime? nextCalibrationDue, String? description, Map<String, dynamic>? settings, int reportingInterval, bool alertEnabled
});




}
/// @nodoc
class __$SensorConfigurationCopyWithImpl<$Res>
    implements _$SensorConfigurationCopyWith<$Res> {
  __$SensorConfigurationCopyWithImpl(this._self, this._then);

  final _SensorConfiguration _self;
  final $Res Function(_SensorConfiguration) _then;

/// Create a copy of SensorConfiguration
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sensorId = null,Object? name = null,Object? type = null,Object? location = null,Object? thresholds = null,Object? latitude = null,Object? longitude = null,Object? isActive = null,Object? lastCalibration = null,Object? nextCalibrationDue = freezed,Object? description = freezed,Object? settings = freezed,Object? reportingInterval = null,Object? alertEnabled = null,}) {
  return _then(_SensorConfiguration(
sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as SensorType,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,thresholds: null == thresholds ? _self._thresholds : thresholds // ignore: cast_nullable_to_non_nullable
as Map<String, ThresholdConfig>,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,lastCalibration: null == lastCalibration ? _self.lastCalibration : lastCalibration // ignore: cast_nullable_to_non_nullable
as DateTime,nextCalibrationDue: freezed == nextCalibrationDue ? _self.nextCalibrationDue : nextCalibrationDue // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,settings: freezed == settings ? _self._settings : settings // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,reportingInterval: null == reportingInterval ? _self.reportingInterval : reportingInterval // ignore: cast_nullable_to_non_nullable
as int,alertEnabled: null == alertEnabled ? _self.alertEnabled : alertEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ThresholdConfig {

 double get warningMin; double get warningMax; double get criticalMin; double get criticalMax; AlertPriority get priority; bool get enabled;
/// Create a copy of ThresholdConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ThresholdConfigCopyWith<ThresholdConfig> get copyWith => _$ThresholdConfigCopyWithImpl<ThresholdConfig>(this as ThresholdConfig, _$identity);

  /// Serializes this ThresholdConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ThresholdConfig&&(identical(other.warningMin, warningMin) || other.warningMin == warningMin)&&(identical(other.warningMax, warningMax) || other.warningMax == warningMax)&&(identical(other.criticalMin, criticalMin) || other.criticalMin == criticalMin)&&(identical(other.criticalMax, criticalMax) || other.criticalMax == criticalMax)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,warningMin,warningMax,criticalMin,criticalMax,priority,enabled);

@override
String toString() {
  return 'ThresholdConfig(warningMin: $warningMin, warningMax: $warningMax, criticalMin: $criticalMin, criticalMax: $criticalMax, priority: $priority, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $ThresholdConfigCopyWith<$Res>  {
  factory $ThresholdConfigCopyWith(ThresholdConfig value, $Res Function(ThresholdConfig) _then) = _$ThresholdConfigCopyWithImpl;
@useResult
$Res call({
 double warningMin, double warningMax, double criticalMin, double criticalMax, AlertPriority priority, bool enabled
});




}
/// @nodoc
class _$ThresholdConfigCopyWithImpl<$Res>
    implements $ThresholdConfigCopyWith<$Res> {
  _$ThresholdConfigCopyWithImpl(this._self, this._then);

  final ThresholdConfig _self;
  final $Res Function(ThresholdConfig) _then;

/// Create a copy of ThresholdConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? warningMin = null,Object? warningMax = null,Object? criticalMin = null,Object? criticalMax = null,Object? priority = null,Object? enabled = null,}) {
  return _then(_self.copyWith(
warningMin: null == warningMin ? _self.warningMin : warningMin // ignore: cast_nullable_to_non_nullable
as double,warningMax: null == warningMax ? _self.warningMax : warningMax // ignore: cast_nullable_to_non_nullable
as double,criticalMin: null == criticalMin ? _self.criticalMin : criticalMin // ignore: cast_nullable_to_non_nullable
as double,criticalMax: null == criticalMax ? _self.criticalMax : criticalMax // ignore: cast_nullable_to_non_nullable
as double,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as AlertPriority,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ThresholdConfig].
extension ThresholdConfigPatterns on ThresholdConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ThresholdConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ThresholdConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ThresholdConfig value)  $default,){
final _that = this;
switch (_that) {
case _ThresholdConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ThresholdConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ThresholdConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double warningMin,  double warningMax,  double criticalMin,  double criticalMax,  AlertPriority priority,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ThresholdConfig() when $default != null:
return $default(_that.warningMin,_that.warningMax,_that.criticalMin,_that.criticalMax,_that.priority,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double warningMin,  double warningMax,  double criticalMin,  double criticalMax,  AlertPriority priority,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _ThresholdConfig():
return $default(_that.warningMin,_that.warningMax,_that.criticalMin,_that.criticalMax,_that.priority,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double warningMin,  double warningMax,  double criticalMin,  double criticalMax,  AlertPriority priority,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _ThresholdConfig() when $default != null:
return $default(_that.warningMin,_that.warningMax,_that.criticalMin,_that.criticalMax,_that.priority,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ThresholdConfig implements ThresholdConfig {
  const _ThresholdConfig({required this.warningMin, required this.warningMax, required this.criticalMin, required this.criticalMax, this.priority = AlertPriority.medium, this.enabled = true});
  factory _ThresholdConfig.fromJson(Map<String, dynamic> json) => _$ThresholdConfigFromJson(json);

@override final  double warningMin;
@override final  double warningMax;
@override final  double criticalMin;
@override final  double criticalMax;
@override@JsonKey() final  AlertPriority priority;
@override@JsonKey() final  bool enabled;

/// Create a copy of ThresholdConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ThresholdConfigCopyWith<_ThresholdConfig> get copyWith => __$ThresholdConfigCopyWithImpl<_ThresholdConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ThresholdConfigToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ThresholdConfig&&(identical(other.warningMin, warningMin) || other.warningMin == warningMin)&&(identical(other.warningMax, warningMax) || other.warningMax == warningMax)&&(identical(other.criticalMin, criticalMin) || other.criticalMin == criticalMin)&&(identical(other.criticalMax, criticalMax) || other.criticalMax == criticalMax)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,warningMin,warningMax,criticalMin,criticalMax,priority,enabled);

@override
String toString() {
  return 'ThresholdConfig(warningMin: $warningMin, warningMax: $warningMax, criticalMin: $criticalMin, criticalMax: $criticalMax, priority: $priority, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$ThresholdConfigCopyWith<$Res> implements $ThresholdConfigCopyWith<$Res> {
  factory _$ThresholdConfigCopyWith(_ThresholdConfig value, $Res Function(_ThresholdConfig) _then) = __$ThresholdConfigCopyWithImpl;
@override @useResult
$Res call({
 double warningMin, double warningMax, double criticalMin, double criticalMax, AlertPriority priority, bool enabled
});




}
/// @nodoc
class __$ThresholdConfigCopyWithImpl<$Res>
    implements _$ThresholdConfigCopyWith<$Res> {
  __$ThresholdConfigCopyWithImpl(this._self, this._then);

  final _ThresholdConfig _self;
  final $Res Function(_ThresholdConfig) _then;

/// Create a copy of ThresholdConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? warningMin = null,Object? warningMax = null,Object? criticalMin = null,Object? criticalMax = null,Object? priority = null,Object? enabled = null,}) {
  return _then(_ThresholdConfig(
warningMin: null == warningMin ? _self.warningMin : warningMin // ignore: cast_nullable_to_non_nullable
as double,warningMax: null == warningMax ? _self.warningMax : warningMax // ignore: cast_nullable_to_non_nullable
as double,criticalMin: null == criticalMin ? _self.criticalMin : criticalMin // ignore: cast_nullable_to_non_nullable
as double,criticalMax: null == criticalMax ? _self.criticalMax : criticalMax // ignore: cast_nullable_to_non_nullable
as double,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as AlertPriority,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SensorAlert {

 String get id; String get sensorId; String get sensorName; AlertType get type; AlertPriority get priority; String get message; double get triggerValue; double get thresholdValue; String get unit; DateTime get timestamp; AlertStatus get status; String? get acknowledgedBy; DateTime? get acknowledgedAt; String? get resolvedBy; DateTime? get resolvedAt; String? get notes; Map<String, dynamic>? get metadata;
/// Create a copy of SensorAlert
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SensorAlertCopyWith<SensorAlert> get copyWith => _$SensorAlertCopyWithImpl<SensorAlert>(this as SensorAlert, _$identity);

  /// Serializes this SensorAlert to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SensorAlert&&(identical(other.id, id) || other.id == id)&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&(identical(other.sensorName, sensorName) || other.sensorName == sensorName)&&(identical(other.type, type) || other.type == type)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.message, message) || other.message == message)&&(identical(other.triggerValue, triggerValue) || other.triggerValue == triggerValue)&&(identical(other.thresholdValue, thresholdValue) || other.thresholdValue == thresholdValue)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.status, status) || other.status == status)&&(identical(other.acknowledgedBy, acknowledgedBy) || other.acknowledgedBy == acknowledgedBy)&&(identical(other.acknowledgedAt, acknowledgedAt) || other.acknowledgedAt == acknowledgedAt)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other.metadata, metadata));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sensorId,sensorName,type,priority,message,triggerValue,thresholdValue,unit,timestamp,status,acknowledgedBy,acknowledgedAt,resolvedBy,resolvedAt,notes,const DeepCollectionEquality().hash(metadata));

@override
String toString() {
  return 'SensorAlert(id: $id, sensorId: $sensorId, sensorName: $sensorName, type: $type, priority: $priority, message: $message, triggerValue: $triggerValue, thresholdValue: $thresholdValue, unit: $unit, timestamp: $timestamp, status: $status, acknowledgedBy: $acknowledgedBy, acknowledgedAt: $acknowledgedAt, resolvedBy: $resolvedBy, resolvedAt: $resolvedAt, notes: $notes, metadata: $metadata)';
}


}

/// @nodoc
abstract mixin class $SensorAlertCopyWith<$Res>  {
  factory $SensorAlertCopyWith(SensorAlert value, $Res Function(SensorAlert) _then) = _$SensorAlertCopyWithImpl;
@useResult
$Res call({
 String id, String sensorId, String sensorName, AlertType type, AlertPriority priority, String message, double triggerValue, double thresholdValue, String unit, DateTime timestamp, AlertStatus status, String? acknowledgedBy, DateTime? acknowledgedAt, String? resolvedBy, DateTime? resolvedAt, String? notes, Map<String, dynamic>? metadata
});




}
/// @nodoc
class _$SensorAlertCopyWithImpl<$Res>
    implements $SensorAlertCopyWith<$Res> {
  _$SensorAlertCopyWithImpl(this._self, this._then);

  final SensorAlert _self;
  final $Res Function(SensorAlert) _then;

/// Create a copy of SensorAlert
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sensorId = null,Object? sensorName = null,Object? type = null,Object? priority = null,Object? message = null,Object? triggerValue = null,Object? thresholdValue = null,Object? unit = null,Object? timestamp = null,Object? status = null,Object? acknowledgedBy = freezed,Object? acknowledgedAt = freezed,Object? resolvedBy = freezed,Object? resolvedAt = freezed,Object? notes = freezed,Object? metadata = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,sensorName: null == sensorName ? _self.sensorName : sensorName // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AlertType,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as AlertPriority,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,triggerValue: null == triggerValue ? _self.triggerValue : triggerValue // ignore: cast_nullable_to_non_nullable
as double,thresholdValue: null == thresholdValue ? _self.thresholdValue : thresholdValue // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AlertStatus,acknowledgedBy: freezed == acknowledgedBy ? _self.acknowledgedBy : acknowledgedBy // ignore: cast_nullable_to_non_nullable
as String?,acknowledgedAt: freezed == acknowledgedAt ? _self.acknowledgedAt : acknowledgedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,metadata: freezed == metadata ? _self.metadata : metadata // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [SensorAlert].
extension SensorAlertPatterns on SensorAlert {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SensorAlert value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SensorAlert() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SensorAlert value)  $default,){
final _that = this;
switch (_that) {
case _SensorAlert():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SensorAlert value)?  $default,){
final _that = this;
switch (_that) {
case _SensorAlert() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sensorId,  String sensorName,  AlertType type,  AlertPriority priority,  String message,  double triggerValue,  double thresholdValue,  String unit,  DateTime timestamp,  AlertStatus status,  String? acknowledgedBy,  DateTime? acknowledgedAt,  String? resolvedBy,  DateTime? resolvedAt,  String? notes,  Map<String, dynamic>? metadata)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SensorAlert() when $default != null:
return $default(_that.id,_that.sensorId,_that.sensorName,_that.type,_that.priority,_that.message,_that.triggerValue,_that.thresholdValue,_that.unit,_that.timestamp,_that.status,_that.acknowledgedBy,_that.acknowledgedAt,_that.resolvedBy,_that.resolvedAt,_that.notes,_that.metadata);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sensorId,  String sensorName,  AlertType type,  AlertPriority priority,  String message,  double triggerValue,  double thresholdValue,  String unit,  DateTime timestamp,  AlertStatus status,  String? acknowledgedBy,  DateTime? acknowledgedAt,  String? resolvedBy,  DateTime? resolvedAt,  String? notes,  Map<String, dynamic>? metadata)  $default,) {final _that = this;
switch (_that) {
case _SensorAlert():
return $default(_that.id,_that.sensorId,_that.sensorName,_that.type,_that.priority,_that.message,_that.triggerValue,_that.thresholdValue,_that.unit,_that.timestamp,_that.status,_that.acknowledgedBy,_that.acknowledgedAt,_that.resolvedBy,_that.resolvedAt,_that.notes,_that.metadata);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sensorId,  String sensorName,  AlertType type,  AlertPriority priority,  String message,  double triggerValue,  double thresholdValue,  String unit,  DateTime timestamp,  AlertStatus status,  String? acknowledgedBy,  DateTime? acknowledgedAt,  String? resolvedBy,  DateTime? resolvedAt,  String? notes,  Map<String, dynamic>? metadata)?  $default,) {final _that = this;
switch (_that) {
case _SensorAlert() when $default != null:
return $default(_that.id,_that.sensorId,_that.sensorName,_that.type,_that.priority,_that.message,_that.triggerValue,_that.thresholdValue,_that.unit,_that.timestamp,_that.status,_that.acknowledgedBy,_that.acknowledgedAt,_that.resolvedBy,_that.resolvedAt,_that.notes,_that.metadata);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SensorAlert implements SensorAlert {
  const _SensorAlert({required this.id, required this.sensorId, required this.sensorName, required this.type, required this.priority, required this.message, required this.triggerValue, required this.thresholdValue, required this.unit, required this.timestamp, required this.status, this.acknowledgedBy, this.acknowledgedAt, this.resolvedBy, this.resolvedAt, this.notes, final  Map<String, dynamic>? metadata}): _metadata = metadata;
  factory _SensorAlert.fromJson(Map<String, dynamic> json) => _$SensorAlertFromJson(json);

@override final  String id;
@override final  String sensorId;
@override final  String sensorName;
@override final  AlertType type;
@override final  AlertPriority priority;
@override final  String message;
@override final  double triggerValue;
@override final  double thresholdValue;
@override final  String unit;
@override final  DateTime timestamp;
@override final  AlertStatus status;
@override final  String? acknowledgedBy;
@override final  DateTime? acknowledgedAt;
@override final  String? resolvedBy;
@override final  DateTime? resolvedAt;
@override final  String? notes;
 final  Map<String, dynamic>? _metadata;
@override Map<String, dynamic>? get metadata {
  final value = _metadata;
  if (value == null) return null;
  if (_metadata is EqualUnmodifiableMapView) return _metadata;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of SensorAlert
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SensorAlertCopyWith<_SensorAlert> get copyWith => __$SensorAlertCopyWithImpl<_SensorAlert>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SensorAlertToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SensorAlert&&(identical(other.id, id) || other.id == id)&&(identical(other.sensorId, sensorId) || other.sensorId == sensorId)&&(identical(other.sensorName, sensorName) || other.sensorName == sensorName)&&(identical(other.type, type) || other.type == type)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.message, message) || other.message == message)&&(identical(other.triggerValue, triggerValue) || other.triggerValue == triggerValue)&&(identical(other.thresholdValue, thresholdValue) || other.thresholdValue == thresholdValue)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.status, status) || other.status == status)&&(identical(other.acknowledgedBy, acknowledgedBy) || other.acknowledgedBy == acknowledgedBy)&&(identical(other.acknowledgedAt, acknowledgedAt) || other.acknowledgedAt == acknowledgedAt)&&(identical(other.resolvedBy, resolvedBy) || other.resolvedBy == resolvedBy)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt)&&(identical(other.notes, notes) || other.notes == notes)&&const DeepCollectionEquality().equals(other._metadata, _metadata));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,sensorId,sensorName,type,priority,message,triggerValue,thresholdValue,unit,timestamp,status,acknowledgedBy,acknowledgedAt,resolvedBy,resolvedAt,notes,const DeepCollectionEquality().hash(_metadata));

@override
String toString() {
  return 'SensorAlert(id: $id, sensorId: $sensorId, sensorName: $sensorName, type: $type, priority: $priority, message: $message, triggerValue: $triggerValue, thresholdValue: $thresholdValue, unit: $unit, timestamp: $timestamp, status: $status, acknowledgedBy: $acknowledgedBy, acknowledgedAt: $acknowledgedAt, resolvedBy: $resolvedBy, resolvedAt: $resolvedAt, notes: $notes, metadata: $metadata)';
}


}

/// @nodoc
abstract mixin class _$SensorAlertCopyWith<$Res> implements $SensorAlertCopyWith<$Res> {
  factory _$SensorAlertCopyWith(_SensorAlert value, $Res Function(_SensorAlert) _then) = __$SensorAlertCopyWithImpl;
@override @useResult
$Res call({
 String id, String sensorId, String sensorName, AlertType type, AlertPriority priority, String message, double triggerValue, double thresholdValue, String unit, DateTime timestamp, AlertStatus status, String? acknowledgedBy, DateTime? acknowledgedAt, String? resolvedBy, DateTime? resolvedAt, String? notes, Map<String, dynamic>? metadata
});




}
/// @nodoc
class __$SensorAlertCopyWithImpl<$Res>
    implements _$SensorAlertCopyWith<$Res> {
  __$SensorAlertCopyWithImpl(this._self, this._then);

  final _SensorAlert _self;
  final $Res Function(_SensorAlert) _then;

/// Create a copy of SensorAlert
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sensorId = null,Object? sensorName = null,Object? type = null,Object? priority = null,Object? message = null,Object? triggerValue = null,Object? thresholdValue = null,Object? unit = null,Object? timestamp = null,Object? status = null,Object? acknowledgedBy = freezed,Object? acknowledgedAt = freezed,Object? resolvedBy = freezed,Object? resolvedAt = freezed,Object? notes = freezed,Object? metadata = freezed,}) {
  return _then(_SensorAlert(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sensorId: null == sensorId ? _self.sensorId : sensorId // ignore: cast_nullable_to_non_nullable
as String,sensorName: null == sensorName ? _self.sensorName : sensorName // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AlertType,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as AlertPriority,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,triggerValue: null == triggerValue ? _self.triggerValue : triggerValue // ignore: cast_nullable_to_non_nullable
as double,thresholdValue: null == thresholdValue ? _self.thresholdValue : thresholdValue // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AlertStatus,acknowledgedBy: freezed == acknowledgedBy ? _self.acknowledgedBy : acknowledgedBy // ignore: cast_nullable_to_non_nullable
as String?,acknowledgedAt: freezed == acknowledgedAt ? _self.acknowledgedAt : acknowledgedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,resolvedBy: freezed == resolvedBy ? _self.resolvedBy : resolvedBy // ignore: cast_nullable_to_non_nullable
as String?,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,metadata: freezed == metadata ? _self._metadata : metadata // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
