import 'package:flutter/material.dart';
import 'model/activity_model.dart';
import 'add_activity_page.dart';
import 'activity_detail_page.dart';
import 'dart:math';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Activity> activities = [];

  String _generateId() =>
      DateTime.now().millisecondsSinceEpoch.toString() + Random().nextInt(999).toString();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Activity Tracker'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push<Activity?>(
                  context,
                  MaterialPageRoute(builder: (context) => const AddActivityPage()),
                );
                if (result != null) {
                  setState(() {
                    final activityWithId = Activity(
                      id: _generateId(),
                      name: result.name,
                      category: result.category,
                      durationHours: result.durationHours,
                      isDone: result.isDone,
                      notes: result.notes,
                    );
                    activities.add(activityWithId);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Aktivitas berhasil ditambahkan')),
                  );
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah Aktivitas Baru'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: activities.isEmpty
                  ? const Center(
                      child: Text('Belum ada aktivitas. Tambah aktivitas baru.'),
                    )
                  : ListView.builder(
                      itemCount: activities.length,
                      itemBuilder: (context, index) {
                        final a = activities[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(a.name),
                            subtitle: Text('${a.category} • ${a.durationHours} jam'),
                            trailing: Icon(
                              a.isDone ? Icons.check_circle : Icons.pending,
                              color: a.isDone ? Colors.green : Colors.orange,
                            ),
                            onTap: () async {
                              final res = await Navigator.push<Map?>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ActivityDetailPage(
                                    activity: a,
                                    index: index,
                                  ),
                                ),
                              );
                              if (res != null &&
                                  res['delete'] == true &&
                                  res['index'] == index) {
                                setState(() {
                                  activities.removeAt(index);
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Aktivitas dihapus')),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
