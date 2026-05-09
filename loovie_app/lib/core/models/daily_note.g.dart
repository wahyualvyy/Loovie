// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DailyNote _$DailyNoteFromJson(Map<String, dynamic> json) => DailyNote(
      id: (json['id'] as num).toInt(),
      userId: (json['userId'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => DailyNoteItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      photoUrl: json['photoUrl'] as String?,
      noteDate: DateTime.parse(json['noteDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$DailyNoteToJson(DailyNote instance) => <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'title': instance.title,
      'description': instance.description,
      'items': instance.items,
      'photoUrl': instance.photoUrl,
      'noteDate': instance.noteDate.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

DailyNoteItem _$DailyNoteItemFromJson(Map<String, dynamic> json) =>
    DailyNoteItem(
      id: (json['id'] as num).toInt(),
      noteId: (json['noteId'] as num).toInt(),
      itemName: json['itemName'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
    );

Map<String, dynamic> _$DailyNoteItemToJson(DailyNoteItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'noteId': instance.noteId,
      'itemName': instance.itemName,
      'price': instance.price,
      'quantity': instance.quantity,
    };

