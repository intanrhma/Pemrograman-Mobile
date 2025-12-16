import 'dart:typed_data';
import 'package:hive/hive.dart';

part 'book.g.dart';

/// ❗ PENTING
/// - typeId = 0 → JANGAN PERNAH DIUBAH
/// - Urutan HiveField JANGAN DIUBAH
@HiveType(typeId: 0)
class Book extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String author;

  @HiveField(2)
  String description;

  @HiveField(3)
  String status; 
  // Belum Dibaca | Sedang Dibaca | Selesai

  @HiveField(4)
  String? imagePath; 
  // Android / Desktop

  @HiveField(5)
  Uint8List? imageBytes; 
  // Web (Chrome)

  Book({
    required this.title,
    required this.author,
    required this.description,
    required this.status,
    this.imagePath,
    this.imageBytes,
  });
}
