import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/shared/providers/work_log_provider.dart';

class WorkLogsPage extends ConsumerWidget {
  const WorkLogsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workLogsAsync = ref.watch(
      workLogsProvider(
        WorkLogFilter(
          fromDate: DateTime.now().subtract(const Duration(days: 30)),
          toDate: DateTime.now(),
        ),
      ),
    );
    final weeklySummaryAsync = ref.watch(weeklySummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Kerja'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6366F1),
        onPressed: () => _showAddWorkLogDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Weekly Summary
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: weeklySummaryAsync.when(
              data: (summary) => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Jam Kerja Minggu Ini',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(
                      '${summary['total_hours'] ?? 0} jam',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6366F1)),
                    ),
                  ],
                ),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (err, stack) => Text('Error: $err'),
            ),
          ),
          // Work Logs List
          Expanded(
            child: workLogsAsync.when(
              data: (logs) {
                if (logs.isEmpty) {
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
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: ListTile(
                        title: Text(log.description),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${log.logDate.toString().split(' ')[0]} • ${log.durationMinutes} menit'),
                            if (log.projectTag != null)
                              Text('Tag: ${log.projectTag}'),
                          ],
                        ),
                        onTap: () => _showEditWorkLogDialog(context, ref, log),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddWorkLogDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Catatan Kerja'),
        content: const SizedBox(
          height: 200,
          child: Column(
            children: [
              TextField(decoration: InputDecoration(hintText: 'Deskripsi')),
              TextField(decoration: InputDecoration(hintText: 'Project Tag')),
              TextField(decoration: InputDecoration(hintText: 'Jam Mulai')),
              TextField(decoration: InputDecoration(hintText: 'Jam Selesai')),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(onPressed: () {}, child: const Text('Simpan')),
        ],
      ),
    );
  }

  void _showEditWorkLogDialog(
      BuildContext context, WidgetRef ref, dynamic log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Catatan Kerja'),
        content: const SizedBox(height: 200),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(onPressed: () {}, child: const Text('Simpan')),
        ],
      ),
    );
  }
}

