import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// =======================
// MODEL NOTE
// =======================
class Note {
  String title;
  String content;
  String category;
  DateTime createdAt;

  Note({
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
  });
}

// =======================
// MAIN
// =======================
void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pinkTheme = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xffFFF5F7),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xffF48FB1),
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDarkMode ? ThemeData.dark() : pinkTheme,
      home: HomePage(toggleTheme: toggleTheme),
    );
  }
}

// =======================
// HOME PAGE
// =======================
class HomePage extends StatefulWidget {
  final VoidCallback toggleTheme;

  const HomePage({super.key, required this.toggleTheme});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Note> notes = [];

  String selectedCategory = 'Semua';

  final List<String> categories = [
    'Semua',
    'Kuliah',
    'Organisasi',
    'Pribadi',
    'Lain-lain',
  ];

  List<Note> get filteredNotes {
    if (selectedCategory == 'Semua') return notes;
    return notes.where((n) => n.category == selectedCategory).toList();
  }

  IconData getIcon(String category) {
    switch (category) {
      case 'Kuliah':
        return Icons.school;
      case 'Organisasi':
        return Icons.groups;
      case 'Pribadi':
        return Icons.person;
      default:
        return Icons.folder;
    }
  }

  Color getCategoryColor(String category) {
    switch (category) {
      case 'Kuliah':
        return Colors.blue;
      case 'Organisasi':
        return Colors.green;
      case 'Pribadi':
        return Colors.purple;
      default:
        return Colors.orange;
    }
  }

  Future<void> addNote() async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const NoteFormPage()),
    );

    if (result != null) {
      setState(() {
        notes.add(result);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Catatan ditambahkan")),
      );
    }
  }

  Future<void> editNote(int index) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteFormPage(existingNote: notes[index]),
      ),
    );

    if (result != null) {
      setState(() {
        notes[index] = result;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✏️ Catatan diperbarui")),
      );
    }
  }

  void deleteNote(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Catatan?"),
        content: const Text(
            "Catatan yang dihapus tidak bisa dikembalikan lagi."),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                notes.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: const Text("Hapus"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xffF8BBD0), Color(0xffF48FB1)],
            ),
          ),
        ),
        title: const Text(
          'Catatan Mahasiswa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.dark_mode),
            onPressed: widget.toggleTheme,
          ),
        ],
      ),
      body: Column(
        children: [
          // FILTER
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField(
              value: selectedCategory,
              items: categories
                  .map((e) =>
                      DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
              decoration: InputDecoration(
                labelText: 'Filter Kategori',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          // LIST
          Expanded(
            child: filteredNotes.isEmpty
                ? const Center(
                    child: Text(
                      "Belum ada catatan 😴",
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredNotes.length,
                    itemBuilder: (context, index) {
                      final note = filteredNotes[index];

                      return TweenAnimationBuilder(
                        duration:
                            const Duration(milliseconds: 400),
                        tween: Tween(begin: 0.9, end: 1.0),
                        builder: (context, value, child) {
                          return Transform.scale(
                              scale: value, child: child);
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          elevation: 6,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  getCategoryColor(
                                      note.category),
                              child: Icon(
                                getIcon(note.category),
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              note.title,
                              style: const TextStyle(
                                  fontWeight:
                                      FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  note.content,
                                  maxLines: 1,
                                  overflow:
                                      TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat(
                                          'dd MMM yyyy • HH:mm')
                                      .format(
                                          note.createdAt),
                                  style: const TextStyle(
                                      fontSize: 12),
                                ),
                              ],
                            ),
                            onTap: () =>
                                editNote(index),
                            trailing: IconButton(
                              icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red),
                              onPressed: () =>
                                  deleteNote(index),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xffF48FB1),
        onPressed: addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// =======================
// NOTE FORM
// =======================
class NoteFormPage extends StatefulWidget {
  final Note? existingNote;

  const NoteFormPage({super.key, this.existingNote});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController contentController;

  String selectedCategory = 'Kuliah';

  final List<String> categories = [
    'Kuliah',
    'Organisasi',
    'Pribadi',
    'Lain-lain'
  ];

  bool get isEdit => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    titleController =
        TextEditingController(text: widget.existingNote?.title ?? '');
    contentController = TextEditingController(
        text: widget.existingNote?.content ?? '');

    if (isEdit) {
      selectedCategory =
          widget.existingNote!.category;
    }
  }

  void saveNote() {
    if (!_formKey.currentState!.validate()) return;

    final newNote = Note(
      title: titleController.text,
      content: contentController.text,
      category: selectedCategory,
      createdAt: DateTime.now(),
    );

    Navigator.pop(context, newNote);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(isEdit ? 'Edit Catatan' : 'Tambah Catatan'),
        backgroundColor: const Color(0xffF8BBD0),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                validator: (v) =>
                    v!.isEmpty ? 'Judul wajib diisi' : null,
                decoration: InputDecoration(
                  labelText: 'Judul',
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: contentController,
                validator: (v) =>
                    v!.isEmpty ? 'Isi tidak boleh kosong' : null,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Isi Catatan',
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField(
                value: selectedCategory,
                items: categories
                    .map((e) => DropdownMenuItem(
                        value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xffF48FB1),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                                16)),
                  ),
                  onPressed: saveNote,
                  icon: const Icon(Icons.save),
                  label:
                      const Text("Simpan Catatan"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
