import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../shared/skeleton_loader.dart';
import '../../shared/empty_state.dart';
import '../../shared/animations.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _filterType = 'semua'; // semua, income, expense
  String _filterPeriod = 'bulan'; // hari, minggu, bulan
  final _currencyFormatter = NumberFormat('#,##0', 'id_ID');
  bool _isLoading = false; // Loading state for demo

  // Mock transactions data
  final List<Map<String, dynamic>> _transactions = [
    {
      'id': 1,
      'type': 'expense',
      'category': 'Makanan',
      'icon': '🍔',
      'amount': 45000,
      'description': 'Makan siang di Starbucks',
      'date': DateTime.now(),
    },
    {
      'id': 2,
      'type': 'expense',
      'category': 'Transportasi',
      'icon': '🚗',
      'amount': 25000,
      'description': 'Grab ke kantor',
      'date': DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      'id': 3,
      'type': 'income',
      'category': 'Gaji',
      'icon': '💰',
      'amount': 5000000,
      'description': 'Gaji bulanan',
      'date': DateTime.now().subtract(const Duration(days: 5)),
    },
    {
      'id': 4,
      'type': 'expense',
      'category': 'Belanja',
      'icon': '🛍️',
      'amount': 150000,
      'description': 'Belanja groceries',
      'date': DateTime.now().subtract(const Duration(days: 2)),
    },
  ];

  List<Map<String, dynamic>> get _filteredTransactions {
    return _transactions.where((t) {
      if (_filterType != 'semua' && t['type'] != _filterType) {
        return false;
      }
      return true;
    }).toList();
  }

  Color _getAmountColor(String type) {
    return type == 'income' ? Colors.green : Colors.red;
  }

  String _getAmountPrefix(String type) {
    return type == 'income' ? '+' : '-';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Transaksi',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                // Type Filter
                Wrap(
                  spacing: 8,
                  children: ['semua', 'income', 'expense'].map((type) {
                    final labels = {
                      'semua': 'Semua',
                      'income': 'Pemasukan',
                      'expense': 'Pengeluaran',
                    };
                    return FilterChip(
                      label: Text(labels[type] ?? type),
                      selected: _filterType == type,
                      onSelected: (selected) {
                        setState(() => _filterType = type);
                      },
                      selectedColor: const Color(0xFF6366F1),
                      labelStyle: TextStyle(
                        color: _filterType == type ? Colors.white : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                // Period Filter
                Wrap(
                  spacing: 8,
                  children: ['hari', 'minggu', 'bulan'].map((period) {
                    final labels = {
                      'hari': 'Hari ini',
                      'minggu': 'Minggu ini',
                      'bulan': 'Bulan ini',
                    };
                    return FilterChip(
                      label: Text(labels[period] ?? period),
                      selected: _filterPeriod == period,
                      onSelected: (selected) {
                        setState(() => _filterPeriod = period);
                      },
                      selectedColor: const Color(0xFF10B981),
                      labelStyle: TextStyle(
                        color: _filterPeriod == period
                            ? Colors.white
                            : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Transactions List
          Expanded(
            child: _isLoading
                ? ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: 5,
                    itemBuilder: (context, index) =>
                        const TransactionCardSkeleton(),
                  )
                : _filteredTransactions.isEmpty
                ? NoTransactionsEmpty(
                    onAddTransaction: () {
                      // TODO: Navigate to add transaction
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = _filteredTransactions[index];
                      final date = transaction['date'] as DateTime;
                      final dateStr = DateFormat(
                        'dd MMM yyyy',
                        'id_ID',
                      ).format(date);
                      final timeStr = DateFormat('HH:mm').format(date);

                      return StaggeredItemAnimation(
                        delay: Duration(milliseconds: index * 50),
                        duration: const Duration(milliseconds: 400),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Category Icon
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey.shade100,
                                ),
                                child: Center(
                                  child: Text(
                                    transaction['icon'],
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Transaction Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      transaction['category'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      transaction['description'],
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$dateStr, $timeStr',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              // Amount
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${_getAmountPrefix(transaction['type'])}Rp${_currencyFormatter.format(transaction['amount'])}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _getAmountColor(
                                        transaction['type'],
                                      ),
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  GestureDetector(
                                    onTap: () {
                                      // TODO: Edit transaction
                                    },
                                    child: Icon(
                                      Icons.more_vert,
                                      size: 18,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
