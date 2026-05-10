import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';
import 'package:loovie_app/shared/providers/dashboard_provider.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const Color _primary = Color(0xFF6C3FC5);
const Color _bgColor = Color(0xFFF2F0FA);

// ─── Main Dashboard Page ──────────────────────────────────────────────────────

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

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
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _bgColor,

      // ── Drawer (Sidebar) ──────────────────────────────────────────────────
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: _menuItems.length,
                  itemBuilder: (ctx, i) {
                    final item = _menuItems[i];
                    // Karena ini di halaman Dashboard, index 0 selalu aktif
                    final isActive = i == 0; 
                    return _DrawerMenuItem(
                      icon: isActive ? item.$2 : item.$1,
                      label: item.$3,
                      isActive: isActive,
                      onTap: () {
                        Navigator.of(context).pop(); // Tutup drawer
                        
                        // Gunakan GoRouter untuk pindah halaman
                        if (i == 1) {
                          context.pushReplacement('/transactions');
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

      // ── Body Langsung Menampilkan HomePage ──────────────────────────────────
      body: _HomePage(scaffoldKey: _scaffoldKey),
    );
  }
}

// ─── Drawer Menu Item ─────────────────────────────────────────────────────────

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
          // Active indicator bar kiri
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

// ─── Drawer Logout ────────────────────────────────────────────────────────────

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

// ─── Home Page (Konten Utama Dashboard) ───────────────────────────────────────

class _HomePage extends ConsumerWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;
  const _HomePage({required this.scaffoldKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final weeklyAsync = ref.watch(weeklyComparisonProvider);
    final user = authState.user;

    return CustomScrollView(
      slivers: [
        // ── AppBar ──────────────────────────────────────────────────────────
        SliverAppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          floating: true,
          pinned: false,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              // Hamburger → buka drawer
              GestureDetector(
                onTap: () => scaffoldKey.currentState?.openDrawer(),
                child: const Icon(Icons.menu_rounded,
                    color: Colors.black87, size: 26),
              ),
              const SizedBox(width: 16),
              const Text(
                'Loovie',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _primary,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          actions: [
            // Bell
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded,
                  color: Colors.black87, size: 24),
              onPressed: () {},
            ),
            // Avatar kecil → buka drawer juga
            GestureDetector(
              onTap: () => scaffoldKey.currentState?.openDrawer(),
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                  border:
                      Border.all(color: _primary.withOpacity(0.3), width: 1.5),
                ),
                child: user?.profilePhotoUrl != null
                    ? ClipOval(
                        child: Image.network(user!.profilePhotoUrl!,
                            fit: BoxFit.cover))
                    : ClipOval(
                        child: Icon(Icons.person_rounded,
                            size: 20, color: Colors.grey.shade400)),
              ),
            ),
          ],
        ),

        // ── Content ─────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Balance Card Slider
              summaryAsync.when(
                data: (summary) => _BalanceCardSlider(summary: summary),
                loading: () => const _Skeleton(height: 160, mx: 20),
                error: (e, _) => _ErrorTile(message: '$e'),
              ),

              const SizedBox(height: 28),

              // Ringkasan Mingguan
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Ringkasan Mingguan',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 14),
              weeklyAsync.when(
                data: (data) => _WeeklyChart(data: data),
                loading: () => const _Skeleton(height: 180, mx: 20),
                error: (e, _) => _ErrorTile(message: '$e'),
              ),

              const SizedBox(height: 28),

              // Transaksi Terbaru
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Transaksi Terbaru',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 14),
              const _RecentTransactions(),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Balance Card Slider ──────────────────────────────────────────────────────

class _BalanceCardSlider extends StatefulWidget {
  final Map<String, dynamic> summary;
  const _BalanceCardSlider({required this.summary});

  @override
  State<_BalanceCardSlider> createState() => _BalanceCardSliderState();
}

class _BalanceCardSliderState extends State<_BalanceCardSlider> {
  final PageController _ctrl = PageController(viewportFraction: 0.88);
  int _page = 0;

  final _cards = [
    {'label': 'Saldo Anda', 'key': 'balance'},
    {'label': 'Pemasukan', 'key': 'income'},
    {'label': 'Pengeluaran', 'key': 'expense'},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _ctrl,
            itemCount: _cards.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (ctx, i) {
              final card = _cards[i];
              final value = widget.summary[card['key']] ?? 0;
              return Padding(
                padding: EdgeInsets.only(
                  left: i == 0 ? 20 : 8,
                  right: i == _cards.length - 1 ? 20 : 8,
                ),
                child: _BalanceCard(label: card['label']!, value: value),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _cards.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _page == i ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _page == i ? _primary : _primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final String label;
  final dynamic value;
  const _BalanceCard({required this.label, required this.value});

  String _fmt(dynamic v) {
    final n = (v is int || v is double) ? v.toInt() : int.tryParse('$v') ?? 0;
    return n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C3FC5), Color(0xFF9B6DFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.all(24),
      child: Stack(
        children: [
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: CustomPaint(
              size: const Size(double.infinity, 80),
              painter: _WavePainter(),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 8),
              Text(
                'Rp ${_fmt(value)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Update terakhir: Hari ini ${TimeOfDay.now().format(context)}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.5)
        ..quadraticBezierTo(size.width * 0.4, size.height * 0.1, size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()
        ..color = Colors.white.withOpacity(0.08)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.8)
        ..quadraticBezierTo(
            size.width * 0.5, size.height * 0.4, size.width, size.height * 0.2)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()
        ..color = Colors.white.withOpacity(0.05)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Weekly Chart ─────────────────────────────────────────────────────────────

class _WeeklyChart extends StatelessWidget {
  final Map<String, dynamic> data;
  const _WeeklyChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final points = [120000, 90000, 150000, 110000, 180000, 140000, 210000];
    final days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.only(top: 20, bottom: 12, left: 8, right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 130,
              child: CustomPaint(
                painter: _LinePainter(points: points),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: days
                  .map((d) => Text(d,
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFFBBBBBB))))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<int> points;
  const _LinePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = points.reduce((a, b) => a > b ? a : b).toDouble();
    final minVal = points.reduce((a, b) => a < b ? a : b).toDouble();
    final range = (maxVal - minVal == 0) ? 1.0 : maxVal - minVal;

    List<Offset> offsets = [];
    for (int i = 0; i < points.length; i++) {
      final x = i * size.width / (points.length - 1);
      final norm = (points[i] - minVal) / range;
      final y = size.height - norm * size.height * 0.82 - size.height * 0.06;
      offsets.add(Offset(x, y));
    }

    final fillPath = Path()..moveTo(offsets.first.dx, size.height);
    fillPath.lineTo(offsets.first.dx, offsets.first.dy);
    for (int i = 1; i < offsets.length; i++) {
      final p = offsets[i - 1];
      final c = offsets[i];
      fillPath.cubicTo(p.dx + (c.dx - p.dx) / 2, p.dy, p.dx + (c.dx - p.dx) / 2,
          c.dy, c.dx, c.dy);
    }
    fillPath
      ..lineTo(offsets.last.dx, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: [_primary.withOpacity(0.18), _primary.withOpacity(0.01)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
    for (int i = 1; i < offsets.length; i++) {
      final p = offsets[i - 1];
      final c = offsets[i];
      linePath.cubicTo(p.dx + (c.dx - p.dx) / 2, p.dy, p.dx + (c.dx - p.dx) / 2,
          c.dy, c.dx, c.dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = _primary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(offsets.last, 5, Paint()..color = _primary);
    canvas.drawCircle(offsets.last, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Recent Transactions ──────────────────────────────────────────────────────

class _RecentTransactions extends StatelessWidget {
  const _RecentTransactions();

  @override
  Widget build(BuildContext context) {
    final txs = [
      _TxData('Belanja Bulanan', '11 Jul 2023, 10:30', -150000,
          Icons.shopping_cart_outlined, const Color(0xFFEDE7F6)),
      _TxData('Kopi Pagi', '11 Jul 2023, 10:30', -35000, Icons.coffee_outlined,
          const Color(0xFFFFF3E0)),
      _TxData('Gaji Masuk', '11 Jul 2023, 10:30', 3500000,
          Icons.account_balance_wallet_outlined, const Color(0xFFD4F0E4)),
      _TxData('Bensin Motor', '11 Jul 2023, 10:30', -50000,
          Icons.local_gas_station_outlined, const Color(0xFFFADDDA)),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: List.generate(txs.length, (i) {
            return Column(
              children: [
                _TxTile(tx: txs[i]),
                if (i < txs.length - 1)
                  Divider(
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                      color: Colors.grey.shade100),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _TxData {
  final String name, date;
  final int amount;
  final IconData icon;
  final Color iconBg;
  const _TxData(this.name, this.date, this.amount, this.icon, this.iconBg);
}

class _TxTile extends StatelessWidget {
  final _TxData tx;
  const _TxTile({required this.tx});

  String _fmt(int v) {
    final s = v.abs().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    return '${v < 0 ? '-' : '+'}Rp $s';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tx.iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(tx.icon, color: _primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.name,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(tx.date,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFFAAAAAA))),
              ],
            ),
          ),
          Text(
            _fmt(tx.amount),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: tx.amount < 0
                  ? const Color(0xFFE24B4A)
                  : const Color(0xFF1D9E75),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _Skeleton extends StatelessWidget {
  final double height;
  final double mx;
  const _Skeleton({required this.height, this.mx = 0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mx),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

class _ErrorTile extends StatelessWidget {
  final String message;
  const _ErrorTile({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFCEBEB),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text('Error: $message',
            style: const TextStyle(color: Color(0xFFA32D2D), fontSize: 13)),
      ),
    );
  }
}