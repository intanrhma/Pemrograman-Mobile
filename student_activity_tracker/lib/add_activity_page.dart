import 'package:flutter/material.dart';
import 'model/activity_model.dart';

class AddActivityPage extends StatefulWidget {
  const AddActivityPage({super.key});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();

  String _category = 'Belajar';
  double _duration = 1;
  bool _isDone = false;

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Validasi'),
          content: const Text('Nama aktivitas wajib diisi.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
      return;
    }

    final newActivity = Activity(
      id: '',
      name: name,
      category: _category,
      durationHours: _duration.round(),
      isDone: _isDone,
      notes: _notesController.text.trim(),
    );

    Navigator.pop(context, newActivity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Aktivitas')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama Aktivitas'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Kategori Aktivitas'),
              items: const [
                DropdownMenuItem(value: 'Belajar', child: Text('Belajar')),
                DropdownMenuItem(value: 'Ibadah', child: Text('Ibadah')),
                DropdownMenuItem(value: 'Olahraga', child: Text('Olahraga')),
                DropdownMenuItem(value: 'Hiburan', child: Text('Hiburan')),
                DropdownMenuItem(value: 'Lainnya', child: Text('Lainnya')),
              ],
              onChanged: (v) => setState(() => _category = v ?? 'Belajar'),
            ),
            const SizedBox(height: 12),
            Text('Durasi (Jam): ${_duration.round()}'),
            Slider(
              value: _duration,
              min: 1,
              max: 8,
              divisions: 7,
              label: _duration.round().toString(),
              onChanged: (v) => setState(() => _duration = v),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Status Aktivitas'),
              subtitle: Text(_isDone ? 'Sudah Selesai' : 'Belum'),
              value: _isDone,
              onChanged: (v) => setState(() => _isDone = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Catatan Tambahan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
