import 'dart:ui'; // <--- Sudah diperbaiki (tanpa as ui)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';
// import 'package:loovie_app/shared/providers/daily_note_provider.dart'; // Uncomment jika sudah menyesuaikan API

// ─── Constants ────────────────────────────────────────────────────────────────
const Color _primary = Color(0xFF5C5EED);
const Color _bgColor = Color(0xFFF8F8FC);

class DailyNotesPage extends ConsumerStatefulWidget {
  const DailyNotesPage({Key? key}) : super(key: key);

  @override
  ConsumerState<DailyNotesPage> createState() => _DailyNotesPageState();
}

class _DailyNotesPageState extends ConsumerState<DailyNotesPage> {
  String _selectedTab = 'Semua';
  final TextEditingController _searchController = TextEditingController();

  // Menu items untuk sidebar (Persis dengan Dashboard & Transactions)
  static const _menuItems = [
    (Icons.home_outlined, Icons.home_rounded, 'Dashboard'),
    (Icons.wallet_outlined, Icons.wallet_rounded, 'Transaksi'),
    (Icons.sticky_note_2_outlined, Icons.sticky_note_2_rounded, 'Note'),
    (Icons.work_outline_rounded, Icons.work_rounded, 'Kerja'),
    (Icons.location_on_outlined, Icons.location_on_rounded, 'Maps'),
    (Icons.settings_outlined, Icons.settings_rounded, 'Settings'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: _bgColor,

      // ── Drawer (Sidebar) Persis seperti Transactions Page ───────────────────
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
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
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  itemCount: _menuItems.length,
                  itemBuilder: (ctx, i) {
                    final item = _menuItems[i];
                    final isActive = i == 2; // Index 2 adalah Note
                    return _DrawerMenuItem(
                      icon: isActive ? item.$2 : item.$1,
                      label: item.$3,
                      isActive: isActive,
                      onTap: () {
                        Navigator.of(context).pop();
                        if (i == 0) {
                          context.pushReplacement('/dashboard');
                        } else if (i == 1) {
                          context.pushReplacement('/transactions');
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
        title: const Text('FinWallet'),
        elevation: 0,
        backgroundColor: _bgColor,
        centerTitle: true,
        titleTextStyle: const TextStyle(
            color: _primary,
            fontSize: 20,
            fontWeight: FontWeight.bold),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: _primary),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black87),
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
      
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catatan Kerja',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari catatan anda...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Tabs
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildTab('Semua'),
                        const SizedBox(width: 8),
                        _buildTab('Penting'),
                        const SizedBox(width: 8),
                        _buildTab('Selesai'),
                        const SizedBox(width: 8),
                        _buildTab('Arsip'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // List Data (Dummy Data berdasarkan gambar)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildNoteCard(
                  type: 'Penting',
                  title: 'Review Budget Q4',
                  subtitle: 'Periksa alokasi dana untuk departemen pemasaran dan sesuaikan dengan target...',
                  time: '24 Okt, 09:00',
                  iconType: 'clock',
                  avatars: ['JD', 'AS'],
                ),
                _buildNoteCard(
                  type: 'Normal',
                  title: 'Invoicing Client: PT. Digital',
                  subtitle: 'Kirimkan tagihan termin kedua untuk proyek pengembangan aplikasi perbankan syariah.',
                  time: 'Besok, 14:00',
                  iconType: 'clock',
                  isCheck: true,
                ),
                _buildNoteCard(
                  type: 'Penting',
                  title: 'Update Security Patch',
                  subtitle: 'Implementasi enkripsi data baru untuk mematuhi regulasi privasi data terbaru dari...',
                  time: '26 Okt, 10:00',
                  iconType: 'calendar',
                  avatars: ['IT'],
                ),
                _buildNoteCard(
                  type: 'Selesai',
                  title: 'Meeting Harian Tim',
                  subtitle: 'Sinkronisasi tugas harian dan penyelesaian kendala teknis API.',
                  time: 'Hari ini, 08:30',
                  iconType: 'check_double',
                  isStrikethrough: true,
                ),
                const SizedBox(height: 8),
                _buildAddNewNoteButton(),
                const SizedBox(height: 80), // Spacer for FAB
              ]),
            ),
          ),
        ],
      ),
      
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: () {
          // TODO: Fungsi Tambah Note
        },
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildTab(String title) {
    final isActive = _selectedTab == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? _primary : const Color(0xFFEAEAF4),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black87,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard({
    required String type,
    required String title,
    required String subtitle,
    required String time,
    required String iconType,
    bool isCheck = false,
    bool isStrikethrough = false,
    List<String> avatars = const [],
  }) {
    Color badgeColor;
    Color badgeTextColor;

    if (type == 'Penting') {
      badgeColor = const Color(0xFFFFEBEE);
      badgeTextColor = const Color(0xFFD32F2F);
    } else if (type == 'Selesai') {
      badgeColor = const Color(0xFFE0F2F1);
      badgeTextColor = const Color(0xFF00897B);
    } else {
      badgeColor = const Color(0xFFE8EAF6);
      badgeTextColor = const Color(0xFF3F51B5);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  type,
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.more_vert, color: Colors.grey, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isStrikethrough ? Colors.grey : Colors.black87,
              decoration: isStrikethrough ? TextDecoration.lineThrough : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontStyle: isStrikethrough ? FontStyle.italic : FontStyle.normal,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    iconType == 'clock' ? Icons.access_time 
                    : iconType == 'calendar' ? Icons.calendar_today_outlined 
                    : Icons.done_all,
                    size: 14,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              if (isCheck)
                const Icon(Icons.check_circle_outline, color: Color(0xFF00897B), size: 22)
              else if (avatars.isNotEmpty)
                Row(
                  children: List.generate(avatars.length, (index) {
                    return Transform.translate(
                      offset: Offset(index * -8.0, 0),
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: index == 0 ? _primary : const Color(0xFF00E676),
                        child: Text(
                          avatars[index],
                          style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }),
                )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddNewNoteButton() {
    return CustomPaint(
      painter: _DashedRectPainter(color: Colors.grey.shade400),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.note_add_outlined, color: _primary),
            ),
            const SizedBox(height: 12),
            const Text(
              'Buat Catatan Baru',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Custom Painter untuk Border Putus-putus (Dashed Border) ──────────────────
class _DashedRectPainter extends CustomPainter {
  final Color color;
  _DashedRectPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(16),
    );

    Path path = Path()..addRRect(rrect);
    Path dashPath = Path();

    for (PathMetric measurePath in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < measurePath.length) {
        dashPath.addPath(
          measurePath.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Drawer Menu Item & Logout (Dibutuhkan untuk Sidebar) ─────────────────────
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