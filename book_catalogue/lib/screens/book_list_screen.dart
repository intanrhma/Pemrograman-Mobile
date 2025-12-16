import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/hive_service.dart';
import 'edit_book_screen.dart';
import 'book_detail_screen.dart';

// ================= THEME =================
const Color kPrimaryColor = Color(0xFF4A6CF7);
const Color kBackgroundColor = Color(0xFFF6F7FB);
const Color kCardColor = Colors.white;
const Color kTextColor = Color(0xFF1F2937);
const Color kSubtitleColor = Color(0xFF6B7280);

// ================= SORT ORDER =================
const Map<String, int> statusOrder = {
  'Belum Dibaca': 0,
  'Sedang Dibaca': 1,
  'Selesai': 2,
};

class BookListScreen extends StatelessWidget {
  const BookListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final box = HiveService().box;

    return Scaffold(
      backgroundColor: kBackgroundColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPrimaryColor,
        onPressed: () => Navigator.pushNamed(context, '/add'),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
      ),
      body: Column(
        children: [
          _header(),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, Box<Book> box, _) {
                if (box.isEmpty) return _emptyState();

                final books = box.values.toList()
                  ..sort((a, b) =>
                      statusOrder[a.status]!
                          .compareTo(statusOrder[b.status]!));

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
                  itemCount: books.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: 18),
                  itemBuilder: (context, index) {
                    return _bookCard(context, books[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ================= HEADER =================
  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: kPrimaryColor,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(40),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Library',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Catatan bacaan pribadiku',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // ================= BOOK CARD =================
  Widget _bookCard(BuildContext context, Book book) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookDetailScreen(book: book),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _image(book),
            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kTextColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book.author,
                    style: const TextStyle(
                      color: kSubtitleColor,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _statusBadge(book.status),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Column(
              children: [
                _actionIcon(
                  icon: Icons.edit_rounded,
                  color: kPrimaryColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditBookScreen(book: book),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _actionIcon(
                  icon: Icons.delete_rounded,
                  color: Colors.redAccent,
                  onTap: () => _confirmDelete(context, book),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= IMAGE =================
  Widget _image(Book book) {
    Widget img;

    if (kIsWeb && book.imageBytes != null) {
      img = Image.memory(book.imageBytes!, fit: BoxFit.cover);
    } else if (!kIsWeb && book.imagePath != null) {
      img = Image.file(File(book.imagePath!), fit: BoxFit.cover);
    } else {
      img = const Icon(
        Icons.menu_book_rounded,
        size: 36,
        color: kSubtitleColor,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 95,
        height: 140,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: img,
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  // ================= EMPTY =================
  Widget _emptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_books_rounded,
              size: 96, color: kPrimaryColor),
          SizedBox(height: 16),
          Text(
            'Belum ada buku',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tambahkan buku favoritmu 📖',
            style: TextStyle(color: kSubtitleColor),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================
  void _confirmDelete(BuildContext context, Book book) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Hapus Buku'),
        content: Text('Yakin ingin menghapus "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () {
              book.delete();
              Navigator.pop(context);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

// ================= ACTION ICON =================
Widget _actionIcon({
  required IconData icon,
  required Color color,
  required VoidCallback onTap,
}) {
  return Material(
    color: color.withOpacity(0.15),
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(icon, color: color, size: 22),
      ),
    ),
  );
}
