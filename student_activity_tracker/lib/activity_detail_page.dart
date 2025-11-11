import 'package:flutter/material.dart';
import 'model/activity_model.dart';

class ActivityDetailPage extends StatelessWidget {
  final Activity activity;
  final int index;

  const ActivityDetailPage({
    super.key,
    required this.activity,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Aktivitas')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                title: Text(activity.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(activity.category),
                trailing: Icon(
                  activity.isDone ? Icons.check_circle : Icons.pending,
                  color: activity.isDone ? Colors.green : Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('Durasi: ${activity.durationHours} jam'),
            const SizedBox(height: 8),
            Text('Status: ${activity.isDone ? 'Selesai' : 'Belum selesai'}'),
            const SizedBox(height: 12),
            const Text('Catatan Tambahan:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(activity.notes.isEmpty ? '- Tidak ada catatan -' : activity.notes),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Konfirmasi'),
                          content: const Text('Apakah Anda yakin ingin menghapus aktivitas ini?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
                          ],
                        ),
                      );

                      if (confirmed == true) {
                        Navigator.pop(context, {'delete': true, 'index': index});
                      }
                    },
                    icon: const Icon(Icons.delete_forever),
                    label: const Text('Hapus Aktivitas'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
