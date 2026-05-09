import 'package:loovie_app/core/models/transaction.dart';
import 'package:loovie_app/core/network/api_client.dart';

class TransactionRepository {
  final ApiClient _apiClient;

  TransactionRepository(this._apiClient);

  /// Get all transactions for current user
  Future<List<Transaction>> getTransactions({
    int? categoryId,
    String? type,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final response = await _apiClient.dio.get(
      '/transactions',
      queryParameters: {
        if (categoryId != null) 'category_id': categoryId,
        if (type != null) 'type': type,
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      },
    );
    final data = response.data['data'] as List?;
    return (data ?? []).map((item) => Transaction.fromJson(item)).toList();
  }

  /// Get single transaction
  Future<Transaction> getTransaction(int id) async {
    final response = await _apiClient.dio.get('/transactions/$id');
    return Transaction.fromJson(response.data['data'] ?? response.data);
  }

  /// Create transaction
  Future<Transaction> createTransaction({
    required int categoryId,
    required String type,
    required double amount,
    required String description,
    required DateTime transactionDate,
  }) async {
    final response = await _apiClient.dio.post(
      '/transactions',
      data: {
        'category_id': categoryId,
        'type': type,
        'amount': amount,
        'description': description,
        'transaction_date': transactionDate.toIso8601String(),
      },
    );
    return Transaction.fromJson(response.data['data'] ?? response.data);
  }

  /// Update transaction
  Future<Transaction> updateTransaction(
    int id, {
    required int categoryId,
    required String type,
    required double amount,
    required String description,
    required DateTime transactionDate,
  }) async {
    final response = await _apiClient.dio.put(
      '/transactions/$id',
      data: {
        'category_id': categoryId,
        'type': type,
        'amount': amount,
        'description': description,
        'transaction_date': transactionDate.toIso8601String(),
      },
    );
    return Transaction.fromJson(response.data['data'] ?? response.data);
  }

  /// Delete transaction
  Future<void> deleteTransaction(int id) async {
    await _apiClient.dio.delete('/transactions/$id');
  }

  /// Get total balance
  Future<Map<String, dynamic>> getBalance() async {
    final response = await _apiClient.dio.get('/transactions/summary/balance');
    return response.data['data'] ?? {};
  }
}

