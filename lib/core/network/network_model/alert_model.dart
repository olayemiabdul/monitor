
import 'package:freezed_annotation/freezed_annotation.dart';

part 'alert_model.freezed.dart'; // Add this line
part 'alert_model.g.dart';       // Add this line

@freezed
abstract class AlertData with _$AlertData {
  const factory AlertData({
    required String id,
    required String sensorId,
    required String message,
    required DateTime timestamp,
    @Default(false) bool acknowledged, // Example of a default value
    // Add other fields relevant to your AlertData model
  }) = _AlertData;

  // This factory constructor is crucial for json_serializable
  factory AlertData.fromJson(Map<String, dynamic> json) => _$AlertDataFromJson(json);
}