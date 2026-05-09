import 'package:json_annotation/json_annotation.dart';

part 'daily_note.g.dart';

@JsonSerializable()
class DailyNote {
  final int id;
  final int userId;
  final String title;
  final String description;
  final List<DailyNoteItem>? items;
  final String? photoUrl;
  final DateTime noteDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyNote({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    this.items,
    this.photoUrl,
    required this.noteDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DailyNote.fromJson(Map<String, dynamic> json) =>
      _$DailyNoteFromJson(json);
  Map<String, dynamic> toJson() => _$DailyNoteToJson(this);
}

@JsonSerializable()
class DailyNoteItem {
  final int id;
  final int noteId;
  final String itemName;
  final double price;
  final int quantity;

  DailyNoteItem({
    required this.id,
    required this.noteId,
    required this.itemName,
    required this.price,
    required this.quantity,
  });

  factory DailyNoteItem.fromJson(Map<String, dynamic> json) =>
      _$DailyNoteItemFromJson(json);
  Map<String, dynamic> toJson() => _$DailyNoteItemToJson(this);

  double get subtotal => price * quantity;
}

