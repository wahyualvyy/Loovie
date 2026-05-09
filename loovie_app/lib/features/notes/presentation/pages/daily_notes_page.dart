import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/shared/providers/daily_note_provider.dart';

class DailyNotesPage extends ConsumerWidget {
  const DailyNotesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(
      dailyNotesProvider(
        DailyNoteFilter(
          fromDate: DateTime.now().subtract(const Duration(days: 30)),
          toDate: DateTime.now(),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Note Pembelian Harian'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6366F1),
        onPressed: () => _showAddNoteDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: notesAsync.when(
        data: (notes) {
          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada note',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              double totalAmount = 0;
              if (note.items != null) {
                for (var item in note.items!) {
                  totalAmount += item.subtotal;
                }
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  title: Text(note.title),
                  subtitle: Text(note.noteDate.toString().split(' ')[0]),
                  trailing: Text(
                    'Rp $totalAmount',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Color(0xFF6366F1)),
                  ),
                  onTap: () => _showEditNoteDialog(context, ref, note),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  void _showAddNoteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Note'),
        content: const SizedBox(
          height: 250,
          child: Column(
            children: [
              TextField(decoration: InputDecoration(hintText: 'Judul')),
              TextField(decoration: InputDecoration(hintText: 'Deskripsi')),
              TextField(decoration: InputDecoration(hintText: 'Nama Item')),
              TextField(decoration: InputDecoration(hintText: 'Harga')),
              TextField(decoration: InputDecoration(hintText: 'Qty')),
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

  void _showEditNoteDialog(BuildContext context, WidgetRef ref, dynamic note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Note'),
        content: const SizedBox(height: 250),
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

