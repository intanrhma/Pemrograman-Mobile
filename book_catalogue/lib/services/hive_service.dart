import 'package:hive_flutter/hive_flutter.dart';
import '../models/book.dart';

class HiveService {
  // ================= SINGLETON =================
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  static const String boxName = 'booksBox';

  late Box<Book> _box;

  Box<Book> get box => _box;

  // ================= INIT =================
  Future<void> init() async {
    await Hive.initFlutter();

    // ⛔ Adapter TIDAK boleh register ulang
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(BookAdapter());
    }

    // ⛔ Jangan ganti nama box setelah dipakai
    _box = await Hive.openBox<Book>(boxName);
  }

  // ================= CRUD =================
  List<Book> getBooks() => _box.values.toList();

  Future<void> addBook(Book book) async {
    await _box.add(book);
  }

  Future<void> updateBook(Book book) async {
    await book.save();
  }

  Future<void> deleteBook(Book book) async {
    await book.delete();
  }

  // ================= SAFE =================
  bool get isEmpty => _box.isEmpty;
}
