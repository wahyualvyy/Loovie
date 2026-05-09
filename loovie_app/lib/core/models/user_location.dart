import 'package:json_annotation/json_annotation.dart';

part 'user_location.g.dart';

@JsonSerializable()
class UserLocation {
  final int id;
  final int userId;
  final double latitude;
  final double longitude;
  final String? address;
  final bool isSharing;
  final DateTime recordedAt;
  final DateTime updatedAt;

  UserLocation({
    required this.id,
    required this.userId,
    required this.latitude,
    required this.longitude,
    this.address,
    required this.isSharing,
    required this.recordedAt,
    required this.updatedAt,
  });

  factory UserLocation.fromJson(Map<String, dynamic> json) =>
      _$UserLocationFromJson(json);
  Map<String, dynamic> toJson() => _$UserLocationToJson(this);
}

