import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:loovie_app/core/models/daily_note.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';
import 'package:loovie_app/shared/providers/daily_note_provider.dart';
import 'package:share_plus/share_plus.dart';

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

  List<Map<String, dynamic>> _convertItems(dynamic items) {
    if (items == null) {
      return <Map<String, dynamic>>[];
    }

    if (items is List) {
      return items
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    return <Map<String, dynamic>>[];
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    final notesAsyncValue = ref.watch(
      dailyNotesProvider(
        DailyNoteFilter(
          fromDate: DateTime.now().subtract(const Duration(days: 30)),
          toDate: DateTime.now(),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: _bgColor,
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
                      child: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _primary.withOpacity(0.2),
                          width: 2,
                        ),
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
                              child: Icon(
                                Icons.person_rounded,
                                size: 36,
                                color: Colors.grey.shade400,
                              ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  itemCount: _menuItems.length,
                  itemBuilder: (ctx, i) {
                    final item = _menuItems[i];
                    final isActive = i == 2;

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
                        } else if (i == 5) {
                          context.pushReplacement('/settings');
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

                  if (context.mounted) {
                    context.go('/login');
                  }
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        title: const Text('FinWallet'),
        elevation: 0,
        backgroundColor: _bgColor,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: _primary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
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
            icon: const Icon(
              Icons.notifications_none,
              color: Colors.black87,
            ),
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
                  border: Border.all(
                    color: _primary.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: user?.profilePhotoUrl != null
                    ? ClipOval(
                        child: Image.network(
                          user!.profilePhotoUrl!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : ClipOval(
                        child: Icon(
                          Icons.person_rounded,
                          size: 20,
                          color: Colors.grey.shade400,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      body: notesAsyncValue.when(
        data: (notes) => _buildNotesList(notes),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        onPressed: () => _showNoteForm(context, null),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildNotesList(List<DailyNote> notes) {
    final filteredNotes = _filterNotes(notes);

    return CustomScrollView(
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
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari catatan anda...',
                    hintStyle: TextStyle(color: Colors.grey.shade500),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.grey,
                    ),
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
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: filteredNotes.isEmpty
              ? SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.note_outlined,
                            size: 48,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Tidak ada catatan',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final note = filteredNotes[index];
                      return _buildNoteCardWithData(note);
                    },
                    childCount: filteredNotes.length,
                  ),
                ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverToBoxAdapter(
            child: filteredNotes.isNotEmpty
                ? const SizedBox(height: 80)
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  List<DailyNote> _filterNotes(List<DailyNote> notes) {
    final keyword = _searchController.text.trim().toLowerCase();

    var result = notes;

    if (keyword.isNotEmpty) {
      result = result.where((note) {
        final title = note.title.toLowerCase();
        final description = note.description.toLowerCase();

        return title.contains(keyword) || description.contains(keyword);
      }).toList();
    }

    // Untuk sementara tab selain Semua belum memfilter data,
    // karena di model DailyNote yang dikirim belum terlihat field status.
    if (_selectedTab == 'Semua') {
      return result;
    }

    return result;
  }

  Widget _buildNoteCardWithData(DailyNote note) {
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EAF6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Normal',
                  style: TextStyle(
                    color: Color(0xFF3F51B5),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    _showNoteForm(context, note);
                  } else if (value == 'delete') {
                    _deleteNote(note.id);
                  } else if (value == 'share') {
                    _shareNote(note);
                  }
                },
                itemBuilder: (BuildContext context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 18),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete,
                          size: 18,
                          color: Color(0xFFE24B4A),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Delete',
                          style: TextStyle(
                            color: Color(0xFFE24B4A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share, size: 18),
                        SizedBox(width: 8),
                        Text('Share'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            note.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            note.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Colors.grey.shade500,
              ),
              const SizedBox(width: 6),
              Text(
                note.noteDate != null
                    ? '${note.noteDate!.day} ${_getMonthName(note.noteDate!.month)}, ${note.noteDate!.hour}:${note.noteDate!.minute.toString().padLeft(2, '0')}'
                    : 'No date',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showNoteForm(BuildContext context, DailyNote? note) {
    final titleController = TextEditingController(text: note?.title ?? '');
    final descriptionController = TextEditingController(
      text: note?.description ?? '',
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(note == null ? 'Buat Catatan Baru' : 'Edit Catatan'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Judul',
                  hintText: 'Masukkan judul catatan',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Masukkan deskripsi catatan',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 5,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final title = titleController.text.trim();
              final description = descriptionController.text.trim();

              if (title.isEmpty || description.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Semua field harus diisi'),
                  ),
                );
                return;
              }

              try {
                if (note == null) {
                  await ref.read(dailyNoteStateProvider.notifier).createDailyNote(
                        title: title,
                        description: description,
                        items: <Map<String, dynamic>>[],
                        noteDate: DateTime.now(),
                      );
                } else {
                  await ref.read(dailyNoteStateProvider.notifier).updateDailyNote(
                        note.id,
                        title: title,
                        description: description,
                        items: _convertItems(note.items),
                      );
                }

                if (!mounted) return;

                ref.invalidate(
                  dailyNotesProvider(
                    DailyNoteFilter(
                      fromDate: DateTime.now().subtract(
                        const Duration(days: 30),
                      ),
                      toDate: DateTime.now(),
                    ),
                  ),
                );

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      note == null
                          ? 'Catatan berhasil dibuat'
                          : 'Catatan berhasil diupdate',
                    ),
                  ),
                );
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Gagal menyimpan catatan: $e'),
                  ),
                );
              }
            },
            child: Text(note == null ? 'Buat' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _deleteNote(int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE24B4A),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              try {
                await ref.read(dailyNoteStateProvider.notifier).deleteDailyNote(
                      id,
                    );

                if (!mounted) return;

                ref.invalidate(
                  dailyNotesProvider(
                    DailyNoteFilter(
                      fromDate: DateTime.now().subtract(
                        const Duration(days: 30),
                      ),
                      toDate: DateTime.now(),
                    ),
                  ),
                );

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Catatan berhasil dihapus'),
                  ),
                );
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Gagal menghapus catatan: $e'),
                  ),
                );
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _shareNote(DailyNote note) {
    final text = '${note.title}\n\n${note.description}';
    Share.share(text, subject: note.title);
  }

  Widget _buildTab(String title) {
    final isActive = _selectedTab == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 8,
        ),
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

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    if (month < 1 || month > 12) {
      return '';
    }

    return months[month - 1];
  }
}

// ─── Custom Painter untuk Border Putus-putus ─────────────────────────────────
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

    final path = Path()..addRRect(rrect);
    final dashPath = Path();

    for (final measurePath in path.computeMetrics()) {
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

// ─── Drawer Menu Item ────────────────────────────────────────────────────────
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
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 2,
            ),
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

// ─── Drawer Logout ───────────────────────────────────────────────────────────
class _DrawerLogout extends StatelessWidget {
  final VoidCallback onTap;

  const _DrawerLogout({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 4,
      ),
      leading: const Icon(
        Icons.power_settings_new_rounded,
        color: Color(0xFFE24B4A),
        size: 24,
      ),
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