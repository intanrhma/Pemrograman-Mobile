import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../models/book.dart';

// ================= THEME =================
const Color kPrimaryColor = Color(0xFF4A6CF7);
const Color kBackgroundColor = Color(0xFFF6F7FB);
const Color kTextColor = Color(0xFF1F2937);
const Color kSubtitleColor = Color(0xFF6B7280);

class BookDetailScreen extends StatelessWidget {
  final Book book;
  const BookDetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: const Text('Detail Buku'),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cover(),
            const SizedBox(height: 24),

            // ================= JUDUL =================
            Text(
              book.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: kTextColor,
              ),
            ),
            const SizedBox(height: 8),

            // ================= PENULIS =================
            Text(
              'oleh ${book.author}',
              style: const TextStyle(
                fontSize: 16,
                color: kSubtitleColor,
              ),
            ),
            const SizedBox(height: 16),

            // ================= STATUS =================
            _statusBadge(book.status),
            const SizedBox(height: 24),

            // ================= DESKRIPSI =================
            const Text(
              'Deskripsi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              book.description,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: kTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= COVER =================
  Widget _cover() {
    Widget image;

    if (kIsWeb && book.imageBytes != null) {
      image = Image.memory(book.imageBytes!, fit: BoxFit.cover);
    } else if (!kIsWeb && book.imagePath != null) {
      image = Image.file(File(book.imagePath!), fit: BoxFit.cover);
    } else {
      image = const Icon(
        Icons.menu_book_rounded,
        size: 80,
        color: kSubtitleColor,
      );
    }

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 180,
          height: 260,
          color: Colors.grey.shade200,
          child: image,
        ),
      ),
    );
  }

  // ================= STATUS =================
  Widget _statusBadge(String status) {
    Color color = status == 'Selesai'
        ? Colors.green
        : status == 'Sedang Dibaca'
            ? Colors.orange
            : kPrimaryColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
