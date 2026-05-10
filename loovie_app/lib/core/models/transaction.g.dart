// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Transaction _$TransactionFromJson(Map<String, dynamic> json) => Transaction(
      id: _parseInt(json['id']),
      userId: _parseInt(json['user_id']),
      categoryId: _parseInt(json['category_id']),
      type: _parseString(json['type']),
      amount: _parseDouble(json['amount']),
      description: _parseString(json['description']),
      transactionDate: _parseDate(json['transaction_date']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );

Map<String, dynamic> _$TransactionToJson(Transaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'category_id': instance.categoryId,
      'type': instance.type,
      'amount': instance.amount,
      'description': instance.description,
      'transaction_date': instance.transactionDate.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
