import 'package:json_annotation/json_annotation.dart';

part 'work_log.g.dart';

@JsonSerializable()
class WorkLog {
  final int id;
  final int userId;
  final String description;
  final String? project;
  @JsonKey(name: 'start_time')
  final DateTime startTime;
  @JsonKey(name: 'end_time')
  final DateTime? endTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkLog({
    required this.id,
    required this.userId,
    required this.description,
    this.project,
    required this.startTime,
    this.endTime,
    required this.createdAt,
    required this.updatedAt,
  });

  int get durationMinutes {
    if (endTime == null) return 0;
    return endTime!.difference(startTime).inMinutes;
  }

  factory WorkLog.fromJson(Map<String, dynamic> json) =>
      _$WorkLogFromJson(json);
  Map<String, dynamic> toJson() => _$WorkLogToJson(this);
}
