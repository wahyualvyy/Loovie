import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/core/models/transaction.dart';
import 'package:loovie_app/core/repositories/transaction_repository.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TransactionRepository(apiClient);
});

final transactionsProvider =
    FutureProvider.family<List<Transaction>, TransactionFilter>(
        (ref, filter) async {
  final repo = ref.watch(transactionRepositoryProvider);
  return repo.getTransactions(
    categoryId: filter.categoryId,
    type: filter.type,
    startDate: filter.startDate,
    endDate: filter.endDate,
  );
});

final balanceProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(transactionRepositoryProvider);
  return repo.getBalance();
});

final transactionStateProvider =
    StateNotifierProvider<TransactionNotifier, TransactionState>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return TransactionNotifier(repo);
});

class TransactionFilter {
  final int? categoryId;
  final String? type;
  final DateTime? startDate;
  final DateTime? endDate;

  TransactionFilter({
    this.categoryId,
    this.type,
    this.startDate,
    this.endDate,
  });
}

class TransactionState {
  final bool isLoading;
  final String? error;

  TransactionState({
    this.isLoading = false,
    this.error,
  });

  TransactionState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return TransactionState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TransactionNotifier extends StateNotifier<TransactionState> {
  final TransactionRepository _repo;

  TransactionNotifier(this._repo) : super(TransactionState());

  Future<void> createTransaction({
    required int categoryId,
    required String type,
    required double amount,
    required String description,
    required DateTime transactionDate,
    required Ref ref,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.createTransaction(
        categoryId: categoryId,
        type: type,
        amount: amount,
        description: description,
        transactionDate: transactionDate,
      );
      state = state.copyWith(isLoading: false);
      // Refresh transactions list
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateTransaction(
    int id, {
    required int categoryId,
    required String type,
    required double amount,
    required String description,
    required DateTime transactionDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.updateTransaction(
        id,
        categoryId: categoryId,
        type: type,
        amount: amount,
        description: description,
        transactionDate: transactionDate,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteTransaction(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.deleteTransaction(id);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

