import 'package:json_annotation/json_annotation.dart';

part 'work_log.g.dart';

@JsonSerializable()
class WorkLog {
  final int id;
  final int userId;
  final String description;
  final String? projectTag;
  final DateTime startTime;
  final DateTime? endTime;
  final DateTime logDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkLog({
    required this.id,
    required this.userId,
    required this.description,
    this.projectTag,
    required this.startTime,
    this.endTime,
    required this.logDate,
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

