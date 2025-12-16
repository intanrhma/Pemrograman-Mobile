import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/book.dart';

class EditBookScreen extends StatefulWidget {
  final Book book;
  const EditBookScreen({super.key, required this.book});

  @override
  State<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends State<EditBookScreen> {
  late TextEditingController title;
  late TextEditingController author;
  late TextEditingController desc;

  String status = 'Belum Dibaca';

  Uint8List? webImage;
  XFile? pickedImage;

  final picker = ImagePicker();

  final List<String> statusOptions = [
    'Belum Dibaca',
    'Sedang Dibaca',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.book.title);
    author = TextEditingController(text: widget.book.author);
    desc = TextEditingController(text: widget.book.description);
    status = widget.book.status;
    webImage = widget.book.imageBytes;
  }

  Future<void> pickImage() async {
    final img = await picker.pickImage(source: ImageSource.gallery);
    if (img == null) return;

    if (kIsWeb) {
      webImage = await img.readAsBytes();
    } else {
      pickedImage = img;
    }
    setState(() {});
  }

  void updateBook() {
    widget.book
      ..title = title.text
      ..author = author.text
      ..description = desc.text
      ..status = status
      ..imageBytes = kIsWeb ? webImage : null
      ..imagePath = kIsWeb ? null : pickedImage?.path
      ..save();

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Edit Buku'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ================= COVER =================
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
                child: _buildImage(),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ================= FORM =================
          _formCard(
            child: Column(
              children: [
                _input(
                  controller: title,
                  label: 'Judul Buku',
                  icon: Icons.book_outlined,
                ),
                const SizedBox(height: 14),
                _input(
                  controller: author,
                  label: 'Penulis',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 14),
                _input(
                  controller: desc,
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
                  onChanged: (v) => setState(() => status = v!),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ================= SAVE BUTTON =================
          ElevatedButton(
            onPressed: updateBook,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A6CF7),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Simpan Perubahan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= HELPERS =================

  Widget _buildImage() {
    if (kIsWeb && webImage != null) {
      return Image.memory(webImage!, fit: BoxFit.cover);
    } else if (!kIsWeb && pickedImage != null) {
      return Image.file(File(pickedImage!.path), fit: BoxFit.cover);
    } else if (!kIsWeb && widget.book.imagePath != null) {
      return Image.file(File(widget.book.imagePath!), fit: BoxFit.cover);
    } else if (kIsWeb && widget.book.imageBytes != null) {
      return Image.memory(widget.book.imageBytes!, fit: BoxFit.cover);
    } else {
      return Container(
        color: Colors.grey.shade200,
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate_outlined,
                  size: 48, color: Colors.grey),
              SizedBox(height: 8),
              Text('Tap untuk ganti cover',
                  style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }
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

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
