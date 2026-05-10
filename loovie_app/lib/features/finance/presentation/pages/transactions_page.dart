import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:loovie_app/shared/providers/transaction_provider.dart';
import 'package:loovie_app/core/models/transaction.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';

// ─── Constants ────────────────────────────────────────────────────────────────
const Color _primary = Color(0xFF6C3FC5);

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({Key? key}) : super(key: key);

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  String _selectedTab = 'semua'; // semua, keluar, masuk, lain
  String _searchQuery = '';
  bool _isSearchVisible = false;
  final _searchController = TextEditingController();
  final _currencyFormatter = NumberFormat('#,##0', 'id_ID');

  late TransactionFilter _filter;

  final Map<String, IconData> _categoryIcons = {
    'Starbucks Coffee': Icons.shopping_bag_outlined,
    'Top Up Saldo': Icons.account_balance_wallet_outlined,
    'Grab Indonesia': Icons.directions_car_outlined,
    'PLN Pascabayar': Icons.bolt_outlined,
    'Kirim dari Budi': Icons.person_add_outlined,
  };

  // Menu items untuk sidebar
  static const _menuItems = [
    (Icons.home_outlined, Icons.home_rounded, 'Dashboard'),
    (Icons.wallet_outlined, Icons.wallet_rounded, 'Transaksi'),
    (Icons.sticky_note_2_outlined, Icons.sticky_note_2_rounded, 'Note'),
    (Icons.work_outline_rounded, Icons.work_rounded, 'Kerja'),
    (Icons.location_on_outlined, Icons.location_on_rounded, 'Maps'),
    (Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    _filter = TransactionFilter(
      type: null,
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      endDate: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider(_filter));
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),

      // ── Drawer (Sidebar) ────────────────────────────────────────────────────
      drawer: Drawer(
        width: MediaQuery.of(context).size.width * 0.80,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Close button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12, right: 16),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          size: 20, color: Colors.black54),
                    ),
                  ),
                ),
              ),

              // Profile section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: _primary.withOpacity(0.2), width: 2),
                        color: Colors.grey.shade200,
                      ),
                      child: user?.profilePhotoUrl != null
                          ? ClipOval(
                              child: Image.network(
                                user!.profilePhotoUrl!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : ClipOval(
                              child: Icon(Icons.person_rounded,
                                  size: 36, color: Colors.grey.shade400),
                            ),
                    ),
                    const SizedBox(width: 14),
                    // Name & email
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'User',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            user?.email ?? '',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black45,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Divider(color: Colors.grey.shade100, height: 1),
              const SizedBox(height: 8),

              // Menu items
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: _menuItems.length,
                  itemBuilder: (ctx, i) {
                    final item = _menuItems[i];
                    final isActive = i == 1; // Index 1 adalah Transaksi
                    return _DrawerMenuItem(
                      icon: isActive ? item.$2 : item.$1,
                      label: item.$3,
                      isActive: isActive,
                      onTap: () {
                        Navigator.of(context).pop(); // Tutup drawer
                        if (i == 0) {
                          // Memaksa reload halaman Dashboard
                          context.pushReplacement('/dashboard');
                        } else if (i == 2) {
                          context.pushReplacement('/daily-notes');
                        } else if (i == 3) {
                          context.pushReplacement('/work-logs');
                        } else if (i == 4) {
                          context.pushReplacement('/maps');
                        }
                      },
                    );
                  },
                ),
              ),

              // Logout
              Divider(color: Colors.grey.shade100, height: 1),
              _DrawerLogout(
                onTap: () async {
                  Navigator.of(context).pop();
                  await ref.read(authStateProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      // ────────────────────────────────────────────────────────────────────────

      appBar: AppBar(
        title: const Text('Transaksi'),
        elevation: 0,
        backgroundColor: const Color(0xFFF8F8FC),
        centerTitle: true,
        titleTextStyle: const TextStyle(
            color: Color(0xFF5C5EED),
            fontSize: 18,
            fontWeight: FontWeight.bold),
        
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.black87),
            onPressed: () {
              Scaffold.of(context).openDrawer(); 
            },
          ),
        ),
        
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black87),
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
                if (!_isSearchVisible) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.black87),
            onPressed: () {},
          ),
          
          Builder(
            builder: (context) => GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                  border: Border.all(color: _primary.withOpacity(0.3), width: 1.5),
                ),
                child: user?.profilePhotoUrl != null
                    ? ClipOval(
                        child: Image.network(user!.profilePhotoUrl!, fit: BoxFit.cover))
                    : ClipOval(
                        child: Icon(Icons.person_rounded, size: 20, color: Colors.grey.shade400)),
              ),
            ),
          ),
        ],
      ),
      body: transactionsAsync.when(
        data: (allTransactions) {
          double totalIncome = 0;
          double totalExpense = 0;
          for (var tx in allTransactions) {
            if (tx.type == 'income') {
              totalIncome += tx.amount;
            } else if (tx.type == 'expense') {
              totalExpense += tx.amount;
            }
          }

          var filteredList = allTransactions.where((tx) {
            if (_selectedTab == 'keluar' && tx.type != 'expense') return false;
            if (_selectedTab == 'masuk' && tx.type != 'income') return false;
            if (_searchQuery.isNotEmpty) {
              if (!tx.description.toLowerCase().contains(_searchQuery)) {
                return false;
              }
            }
            return true;
          }).toList();

          final groupedTransactions = <String, List<Transaction>>{};
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final yesterday = today.subtract(const Duration(days: 1));

          filteredList.sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

          for (var tx in filteredList) {
            final date = tx.transactionDate;
            final txDate = DateTime(date.year, date.month, date.day);

            String groupName;
            if (txDate == today) {
              groupName = 'HARI INI';
            } else if (txDate == yesterday) {
              groupName = 'KEMARIN';
            } else {
              groupName = DateFormat('dd MMM yyyy', 'id_ID').format(date).toUpperCase();
            }

            if (!groupedTransactions.containsKey(groupName)) {
              groupedTransactions[groupName] = [];
            }
            groupedTransactions[groupName]!.add(tx);
          }

          return CustomScrollView(
            slivers: [
              if (_isSearchVisible)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value.toLowerCase());
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari transaksi...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: _buildTotalCards(totalExpense, totalIncome),
              ),
              SliverToBoxAdapter(
                child: _buildTabs(),
              ),
              if (filteredList.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum ada transaksi',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...groupedTransactions.entries.expand((entry) {
                  return [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 12),
                        child: Text(
                          entry.key,
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final tx = entry.value[index];
                          return _buildTransactionCard(tx);
                        },
                        childCount: entry.value.length,
                      ),
                    ),
                  ];
                }).toList(),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text('Error: $err'),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF5C5EED),
        onPressed: () => _showAddTransactionDialog(context, ref),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTotalCards(double totalExpense, double totalIncome) {
    return Column(
      children: [
        _buildSummaryCard(
          title: 'TOTAL PENGELUARAN',
          amount: totalExpense,
          isIncome: false,
          percentage: '12%',
          isPositiveTrend: false,
        ),
        _buildSummaryCard(
          title: 'TOTAL PEMASUKAN',
          amount: totalIncome,
          isIncome: true,
          percentage: '8.4%',
          isPositiveTrend: true,
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required double amount,
    required bool isIncome,
    required String percentage,
    required bool isPositiveTrend,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, top: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isIncome ? const Color(0xFFE0F2F1) : const Color(0xFFFFEBEE),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isIncome ? Icons.trending_up : Icons.trending_down,
                  color: isIncome ? const Color(0xFF00BFA5) : const Color(0xFFE53935),
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Rp${_currencyFormatter.format(amount)}',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.arrow_upward,
                color: isIncome ? const Color(0xFF00BFA5) : const Color(0xFFE53935),
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                percentage,
                style: TextStyle(
                  color: isIncome ? const Color(0xFF00BFA5) : const Color(0xFFE53935),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'vs bulan lalu',
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: SizedBox(
        height: 38,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            _buildTabButton('Semua', 'semua'),
            const SizedBox(width: 12),
            _buildTabButton('Keluar', 'keluar'),
            const SizedBox(width: 12),
            _buildTabButton('Masuk', 'masuk'),
            const SizedBox(width: 12),
            _buildTabButton('Lainnya', 'lain'),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, String value) {
    final isSelected = _selectedTab == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedTab = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5C5EED) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: Colors.grey.shade200),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade800,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Transaction tx) {
    final isIncome = tx.type == 'income';
    final icon = _categoryIcons[tx.description] ??
        (isIncome ? Icons.account_balance_wallet_outlined : Icons.shopping_bag_outlined);

    String categoryName = 'Lainnya';
    if (tx.description.toLowerCase().contains('grab')) {
      categoryName = 'Transportasi';
    } else if (tx.description.toLowerCase().contains('pln')) {
      categoryName = 'Tagihan Listrik';
    } else if (tx.description.toLowerCase().contains('starbucks')) {
      categoryName = 'Pembayaran QR';
    } else if (tx.description.toLowerCase().contains('top up')) {
      categoryName = 'Bank Transfer';
    } else if (tx.description.toLowerCase().contains('budi')) {
      categoryName = 'Transfer Masuk';
    }

    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isIncome ? const Color(0xFFE0F2F1) : const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: isIncome ? const Color(0xFF00BFA5) : const Color(0xFFE53935),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.description,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${DateFormat('HH:mm').format(tx.transactionDate)} • $categoryName',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: PopupMenuButton(
                  padding: EdgeInsets.zero,
                  iconSize: 20,
                  icon: const Icon(Icons.more_vert, color: Colors.black87),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                      onTap: () {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _showAddTransactionDialog(context, ref, tx);
                        });
                      },
                    ),
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Hapus', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                      onTap: () {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _showDeleteConfirm(context, ref, tx.id);
                        });
                      },
                    ),
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.share, size: 18),
                          SizedBox(width: 8),
                          Text('Share Nota'),
                        ],
                      ),
                      onTap: () {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _shareNota(context, tx);
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${isIncome ? '+' : '-'}Rp${_currencyFormatter.format(tx.amount)}',
                style: TextStyle(
                  color: isIncome ? const Color(0xFF00897B) : const Color(0xFFE53935),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddTransactionDialog(BuildContext context, WidgetRef ref, [Transaction? editTx]) {
    final descController = TextEditingController(text: editTx?.description ?? '');
    final amountController = TextEditingController(text: editTx?.amount.toString() ?? '');
    final dateController = TextEditingController(
        text: editTx?.transactionDate != null
            ? DateFormat('dd/MM/yyyy').format(editTx!.transactionDate)
            : DateFormat('dd/MM/yyyy').format(DateTime.now()));
    String selectedType = editTx?.type ?? 'expense';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  editTx == null ? 'Tambah Transaksi' : 'Edit Transaksi',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedType = 'income'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selectedType == 'income'
                                ? Colors.green.withOpacity(0.1)
                                : Colors.grey.shade100,
                            border: Border.all(
                              color: selectedType == 'income' ? Colors.green : Colors.transparent,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Masuk',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedType = 'expense'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selectedType == 'expense'
                                ? Colors.red.withOpacity(0.1)
                                : Colors.grey.shade100,
                            border: Border.all(
                              color: selectedType == 'expense' ? Colors.red : Colors.transparent,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Keluar',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dateController,
                  readOnly: true,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: editTx?.transactionDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      dateController.text = DateFormat('dd/MM/yyyy').format(date);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Tanggal',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                        ),
                        onPressed: () async {
                          final amount = double.tryParse(amountController.text);
                          if (descController.text.isEmpty ||
                              amount == null ||
                              amountController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Mohon lengkapi semua field')),
                            );
                            return;
                          }

                          try {
                            final repo = ref.read(transactionRepositoryProvider);
                            final date = DateFormat('dd/MM/yyyy').parse(dateController.text);

                            if (editTx == null) {
                              await repo.createTransaction(
                                categoryId: 1,
                                type: selectedType,
                                amount: amount,
                                description: descController.text,
                                transactionDate: date,
                              );
                            } else {
                              await repo.updateTransaction(
                                editTx.id,
                                categoryId: 1,
                                type: selectedType,
                                amount: amount,
                                description: descController.text,
                                transactionDate: date,
                              );
                            }

                            if (!context.mounted) return;
                            ref.refresh(transactionsProvider(_filter));
                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(editTx == null
                                    ? 'Transaksi berhasil ditambahkan'
                                    : 'Transaksi berhasil diupdate'),
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        },
                        child: Text(editTx == null ? 'Tambah' : 'Update'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, WidgetRef ref, int txId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text('Transaksi yang dihapus tidak dapat dikembalikan'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              try {
                final repo = ref.read(transactionRepositoryProvider);
                await repo.deleteTransaction(txId);
                if (!context.mounted) return;
                
                ref.refresh(transactionsProvider(_filter));
                Navigator.pop(context);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Transaksi berhasil dihapus')),
                );
              } catch (e) {
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _shareNota(BuildContext context, Transaction tx) {
    final nota = '''
╔════════════════════════════╗
║        NOTA TRANSAKSI      ║
╚════════════════════════════╝

Deskripsi  : ${tx.description}
Tipe       : ${tx.type == 'income' ? 'Pemasukan' : 'Pengeluaran'}
Nominal    : Rp ${_currencyFormatter.format(tx.amount)}
Tanggal    : ${DateFormat('dd MMMM yyyy HH:mm', 'id_ID').format(tx.transactionDate)}

════════════════════════════

    Dibuat oleh: Loovie App
    ${DateTime.now().toString()}
''';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Nota'),
        content: SingleChildScrollView(
          child: SelectableText(
            nota,
            style: const TextStyle(fontFamily: 'Courier'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share functionality coming soon')),
              );
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }
}

// ─── Drawer Menu Item & Logout ────────────────────────────────────────────────
class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: isActive ? _primary.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          if (isActive)
            Positioned(
              left: 0,
              top: 8,
              bottom: 8,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: _primary,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ListTile(
            onTap: onTap,
            dense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            leading: Icon(
              icon,
              color: isActive ? _primary : Colors.black54,
              size: 24,
            ),
            title: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                color: isActive ? _primary : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerLogout extends StatelessWidget {
  final VoidCallback onTap;
  const _DrawerLogout({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 4),
      leading: const Icon(Icons.power_settings_new_rounded,
          color: Color(0xFFE24B4A), size: 24),
      title: const Text(
        'Logout',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFFE24B4A),
        ),
      ),
    );
  }
}