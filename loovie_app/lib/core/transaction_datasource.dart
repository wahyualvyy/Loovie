import 'package:loovie_app/core/database_helper.dart';
import 'package:loovie_app/core/models/transaction.dart';

class TransactionDataSource {
  final DatabaseHelper _database;

  TransactionDataSource(this._database);

  // Local operations
  Future<int> insertTransaction(Transaction transaction) async {
    return await _database.insert(DatabaseHelper.tableTransactions, {
      'type': transaction.type,
      'amount': transaction.amount,
      'description': transaction.description,
      'category_id': transaction.categoryId,
      'transaction_date': transaction.transactionDate.toIso8601String(),
      'user_id': transaction.userId,
      'created_at': transaction.createdAt.toIso8601String(),
      'updated_at': transaction.updatedAt.toIso8601String(),
    });
  }

  Future<List<Transaction>> getLocalTransactions({
    String? type,
    int? categoryId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    String? where;
    List<dynamic> whereArgs = [];

    if (type != null) {
      where = '${DatabaseHelper.columnTransactionType} = ?';
      whereArgs.add(type);
    }

    if (categoryId != null) {
      where = (where != null)
          ? '$where AND ${DatabaseHelper.columnCategoryId} = ?'
          : '${DatabaseHelper.columnCategoryId} = ?';
      whereArgs.add(categoryId);
    }

    if (startDate != null) {
      where = (where != null)
          ? '$where AND ${DatabaseHelper.columnTransactionDate} >= ?'
          : '${DatabaseHelper.columnTransactionDate} >= ?';
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      where = (where != null)
          ? '$where AND ${DatabaseHelper.columnTransactionDate} <= ?'
          : '${DatabaseHelper.columnTransactionDate} <= ?';
      whereArgs.add(endDate.toIso8601String());
    }

    final result = await _database.query(
      DatabaseHelper.tableTransactions,
      where: where != null && where.isNotEmpty ? where : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: '${DatabaseHelper.columnTransactionDate} DESC',
    );

    return result.map((json) => Transaction.fromJson(json)).toList();
  }

  Future<int> updateTransaction(int id, Transaction transaction) async {
    return await _database.update(
      DatabaseHelper.tableTransactions,
      {
        'type': transaction.type,
        'amount': transaction.amount,
        'description': transaction.description,
        'category_id': transaction.categoryId,
        'transaction_date': transaction.transactionDate.toIso8601String(),
        'updated_at': transaction.updatedAt.toIso8601String(),
      },
      where: '${DatabaseHelper.columnId} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    return await _database.delete(
      DatabaseHelper.tableTransactions,
      where: '${DatabaseHelper.columnId} = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>> calculateLocalBalance() async {
    final allTransactions = await getLocalTransactions();

    double totalIncome = 0;
    double totalExpense = 0;

    for (var transaction in allTransactions) {
      if (transaction.type == 'income') {
        totalIncome += transaction.amount;
      } else {
        totalExpense += transaction.amount;
      }
    }

    return {
      'balance': totalIncome - totalExpense,
      'income': totalIncome,
      'expense': totalExpense,
    };
  }
}
