import 'package:json_annotation/json_annotation.dart';

part 'transaction.g.dart';

// --- HELPER FUNCTIONS UNTUK MENGHINDARI ERROR NULL ---

double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

DateTime _parseDate(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  if (value is DateTime) return value;
  return DateTime.now();
}

String _parseString(dynamic value) {
  return value?.toString() ?? '';
}

// -----------------------------------------------------

@JsonSerializable(fieldRename: FieldRename.snake)
class Transaction {
  @JsonKey(fromJson: _parseInt)
  final int id;

  @JsonKey(fromJson: _parseInt)
  final int userId;

  @JsonKey(fromJson: _parseInt)
  final int categoryId;

  @JsonKey(fromJson: _parseString)
  final String type; // 'income' or 'expense'

  @JsonKey(fromJson: _parseDouble)
  final double amount;

  @JsonKey(fromJson: _parseString)
  final String description;

  @JsonKey(fromJson: _parseDate)
  final DateTime transactionDate;

  @JsonKey(fromJson: _parseDate)
  final DateTime createdAt;

  @JsonKey(fromJson: _parseDate)
  final DateTime updatedAt;

  Transaction({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.description,
    required this.transactionDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);

  Map<String, dynamic> toJson() => _$TransactionToJson(this);
}