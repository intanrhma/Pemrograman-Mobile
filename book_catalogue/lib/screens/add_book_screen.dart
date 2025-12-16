import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/hive_service.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _author = TextEditingController();
  final _desc = TextEditingController();

  final picker = ImagePicker();
  Uint8List? webImage;
  XFile? pickedImage;

  String status = 'Belum Dibaca';
  final List<String> statusOptions = [
    'Belum Dibaca',
    'Sedang Dibaca',
    'Selesai',
  ];

  // ================= PICK IMAGE =================
  Future<void> pickImage() async {
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    if (kIsWeb) {
      webImage = await image.readAsBytes();
    } else {
      pickedImage = image;
    }
    setState(() {});
  }

  // ================= SAVE =================
  void saveBook() {
    if (!_formKey.currentState!.validate()) return;

    final book = Book(
      title: _title.text,
      author: _author.text,
      description: _desc.text,
      status: status,
      imagePath: kIsWeb ? null : pickedImage?.path,
      imageBytes: kIsWeb ? webImage : null,
    );

    HiveService().addBook(book);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Tambah Buku'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ================= IMAGE CARD =================
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: kIsWeb
                      ? (webImage != null
                          ? Image.memory(webImage!, fit: BoxFit.cover)
                          : _imagePlaceholder())
                      : (pickedImage != null
                          ? Image.network(pickedImage!.path, fit: BoxFit.cover)
                          : _imagePlaceholder()),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ================= FORM CARD =================
            _formCard(
              child: Column(
                children: [
                  _inputField(
                    controller: _title,
                    label: 'Judul Buku',
                    icon: Icons.book_outlined,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Judul wajib diisi' : null,
                  ),
                  const SizedBox(height: 14),
                  _inputField(
                    controller: _author,
                    label: 'Penulis',
                    icon: Icons.person_outline,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Penulis wajib diisi' : null,
                  ),
                  const SizedBox(height: 14),
                  _inputField(
                    controller: _desc,
                    label: 'Deskripsi',
                    icon: Icons.description_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: status,
                    decoration: const InputDecoration(
                      labelText: 'Status Bacaan',
                      prefixIcon: Icon(Icons.flag_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: statusOptions.map((s) {
                      return DropdownMenuItem(
                        value: s,
                        child: Text(s),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        status = value!;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ================= SAVE BUTTON =================
            ElevatedButton(
              onPressed: saveBook,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A6CF7),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Simpan Buku',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= WIDGETS =================

  Widget _imagePlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined,
                size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Tap untuk pilih cover',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _formCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
