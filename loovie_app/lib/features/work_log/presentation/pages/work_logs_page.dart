import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:loovie_app/shared/providers/work_log_provider.dart';
import 'package:loovie_app/core/models/work_log.dart';

class WorkLogsPage extends ConsumerStatefulWidget {
  const WorkLogsPage({Key? key}) : super(key: key);

  @override
  ConsumerState<WorkLogsPage> createState() => _WorkLogsPageState();
}

class _WorkLogsPageState extends ConsumerState<WorkLogsPage> {
  String _selectedTab = 'semua'; // semua, hari_ini, minggu, bulan
  String _searchQuery = '';
  final _searchController = TextEditingController();
  final _currencyFormatter = NumberFormat('#,##0', 'id_ID');

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    DateTime fromDate = now.subtract(const Duration(days: 30));

    if (_selectedTab == 'hari_ini') {
      fromDate = DateTime(now.year, now.month, now.day);
    } else if (_selectedTab == 'minggu') {
      fromDate = now.subtract(Duration(days: now.weekday - 1));
    } else if (_selectedTab == 'bulan') {
      fromDate = DateTime(now.year, now.month, 1);
    }

    final filter = WorkLogFilter(
      fromDate: fromDate,
      toDate: now,
    );

    final workLogsAsync = ref.watch(workLogsProvider(filter));
    final weeklySummaryAsync = ref.watch(weeklySummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Kerja'),
        elevation: 0,
        backgroundColor: Colors.white,
        titleTextStyle: const TextStyle(
            color: Colors.black, fontSize: 18, fontWeight: FontWeight.w600),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.black),
            onPressed: () {},
          ),
          const Padding(
            padding: EdgeInsets.only(right: 8.0),
            child: CircleAvatar(
              backgroundColor: Color(0xFF6366F1),
              child: Icon(Icons.person, color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Weekly summary
          Padding(
            padding: const EdgeInsets.all(16),
            child: weeklySummaryAsync.when(
              data: (summary) {
                final totalHours = summary['total_hours'] ?? 0;
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF6366F1).withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.timer,
                            color: Color(0xFF6366F1), size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Jam Kerja Minggu Ini',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey)),
                            Text(
                              '$totalHours jam',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6366F1)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _searchQuery = value.toLowerCase());
              },
              decoration: InputDecoration(
                hintText: 'Cari catatan kerja...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
          ),
          // Tab filter
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildTabButton('Semua', 'semua'),
                const SizedBox(width: 8),
                _buildTabButton('Hari Ini', 'hari_ini'),
                const SizedBox(width: 8),
                _buildTabButton('Minggu', 'minggu'),
                const SizedBox(width: 8),
                _buildTabButton('Bulan', 'bulan'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Work logs list
          Expanded(
            child: workLogsAsync.when(
              data: (allLogs) {
                // Filter by search
                final filtered = allLogs.where((log) {
                  if (_searchQuery.isEmpty) return true;
                  return log.description.toLowerCase().contains(_searchQuery) ||
                      (log.project?.toLowerCase().contains(_searchQuery) ??
                          false);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.work, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum ada catatan kerja',
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final log = filtered[index];
                    final duration = log.durationMinutes;
                    final hours = (duration / 60).toStringAsFixed(1);

                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.grey.shade200, width: 1),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.work,
                            color: Colors.blue,
                            size: 24,
                          ),
                        ),
                        title: Text(
                          log.description,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              '${DateFormat('HH:mm').format(log.startTime)} - ${log.endTime != null ? DateFormat('HH:mm').format(log.endTime!) : "Still running"}',
                              style: TextStyle(
                                  color: Colors.grey.shade600, fontSize: 12),
                            ),
                            if (log.project != null)
                              Text(
                                'Project: ${log.project}',
                                style: TextStyle(
                                    color: Colors.grey.shade600, fontSize: 11),
                              ),
                          ],
                        ),
                        trailing: PopupMenuButton(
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
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  _showAddWorkLogDialog(context, ref, log);
                                });
                              },
                            ),
                            PopupMenuItem(
                              child: const Row(
                                children: [
                                  Icon(Icons.delete,
                                      size: 18, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Hapus',
                                      style: TextStyle(color: Colors.red)),
                                ],
                              ),
                              onTap: () {
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  _showDeleteConfirm(context, ref, log.id);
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
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  _shareNota(context, log);
                                });
                              },
                            ),
                          ],
                          child: Icon(Icons.more_vert,
                              color: Colors.grey.shade600),
                        ),
                        onTap: () => _showAddWorkLogDialog(context, ref, log),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline,
                        size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text('Error: $err'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6366F1),
        onPressed: () => _showAddWorkLogDialog(context, ref),
        child: const Icon(Icons.add),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6366F1) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF6366F1) : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _showAddWorkLogDialog(BuildContext context, WidgetRef ref,
      [WorkLog? editLog]) {
    final descController =
        TextEditingController(text: editLog?.description ?? '');
    final projectController =
        TextEditingController(text: editLog?.project ?? '');
    final startTimeController = TextEditingController(
        text: editLog?.startTime != null
            ? DateFormat('dd/MM/yyyy HH:mm').format(editLog!.startTime)
            : '');
    final endTimeController = TextEditingController(
        text: editLog?.endTime != null
            ? DateFormat('dd/MM/yyyy HH:mm').format(editLog!.endTime!)
            : '');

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
                  editLog == null
                      ? 'Tambah Catatan Kerja'
                      : 'Edit Catatan Kerja',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                // Description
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
                // Project
                TextField(
                  controller: projectController,
                  decoration: InputDecoration(
                    labelText: 'Project (Opsional)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Start Time
                TextField(
                  controller: startTimeController,
                  readOnly: true,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: editLog?.startTime ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null && context.mounted) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(
                            editLog?.startTime ?? DateTime.now()),
                      );
                      if (time != null) {
                        final datetime = DateTime(date.year, date.month,
                            date.day, time.hour, time.minute);
                        startTimeController.text =
                            DateFormat('dd/MM/yyyy HH:mm').format(datetime);
                      }
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Waktu Mulai',
                    prefixIcon: const Icon(Icons.access_time),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // End Time
                TextField(
                  controller: endTimeController,
                  readOnly: true,
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: editLog?.endTime ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null && context.mounted) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(
                            editLog?.endTime ?? DateTime.now()),
                      );
                      if (time != null) {
                        final datetime = DateTime(date.year, date.month,
                            date.day, time.hour, time.minute);
                        endTimeController.text =
                            DateFormat('dd/MM/yyyy HH:mm').format(datetime);
                      }
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Waktu Selesai',
                    prefixIcon: const Icon(Icons.access_time),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Buttons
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
                          if (descController.text.isEmpty ||
                              startTimeController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Mohon lengkapi deskripsi dan waktu mulai')),
                            );
                            return;
                          }

                          try {
                            final repo = ref.read(workLogRepositoryProvider);
                            final startTime = DateFormat('dd/MM/yyyy HH:mm')
                                .parse(startTimeController.text);
                            final endTime = endTimeController.text.isNotEmpty
                                ? DateFormat('dd/MM/yyyy HH:mm')
                                    .parse(endTimeController.text)
                                : null;

                            if (editLog == null) {
                              await repo.createWorkLog(
                                description: descController.text,
                                startTime: startTime,
                                endTime: endTime,
                                project: projectController.text.isNotEmpty
                                    ? projectController.text
                                    : null,
                              );
                            } else {
                              await repo.updateWorkLog(
                                editLog.id,
                                description: descController.text,
                                startTime: startTime,
                                endTime: endTime,
                                project: projectController.text.isNotEmpty
                                    ? projectController.text
                                    : null,
                              );
                            }

                            if (!context.mounted) return;
                            ref.refresh(workLogsProvider(WorkLogFilter()));
                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(editLog == null
                                    ? 'Catatan kerja berhasil ditambahkan'
                                    : 'Catatan kerja berhasil diupdate'),
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        },
                        child: Text(editLog == null ? 'Tambah' : 'Update'),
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

  void _showDeleteConfirm(BuildContext context, WidgetRef ref, int logId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan Kerja?'),
        content:
            const Text('Catatan kerja yang dihapus tidak dapat dikembalikan'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              try {
                final repo = ref.read(workLogRepositoryProvider);
                await repo.deleteWorkLog(logId);
                if (!context.mounted) return;
                ref.refresh(workLogsProvider(WorkLogFilter()));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Catatan kerja berhasil dihapus')),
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

  void _shareNota(BuildContext context, WorkLog log) {
    final formatter = NumberFormat('#,##0', 'id_ID');
    final duration = log.durationMinutes;
    final hours = (duration / 60).toStringAsFixed(2);

    final nota = '''
╔════════════════════════════╗
║    CATATAN KERJA (NOTA)     ║
╚════════════════════════════╝

Deskripsi  : ${log.description}
${log.project != null ? 'Project    : ${log.project}\n' : ''}Waktu Mulai: ${DateFormat('dd/MM/yyyy HH:mm').format(log.startTime)}
Waktu Akhir: ${log.endTime != null ? DateFormat('dd/MM/yyyy HH:mm').format(log.endTime!) : 'Belum selesai'}
Durasi     : $hours jam ($duration menit)

════════════════════════════

    Dibuat oleh: Loovie App
    ${DateTime.now().toString()}
''';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Nota Kerja'),
        content: SingleChildScrollView(
          child: SelectableText(
            nota,
            style: const TextStyle(fontFamily: 'Courier', fontSize: 11),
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
                const SnackBar(
                    content: Text('Share functionality coming soon')),
              );
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }
}
