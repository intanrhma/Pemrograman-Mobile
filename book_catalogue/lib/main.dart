import 'package:flutter/material.dart';
import 'services/hive_service.dart';
import 'screens/book_list_screen.dart';
import 'screens/add_book_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⛔ WAJIB: Hive harus di-init sebelum runApp
  await HiveService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daftar Buku Pribadi',

      // ================= THEME =================
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
      ),

      // ================= ROUTING =================
      initialRoute: '/',
      routes: {
        '/': (_) => const BookListScreen(),
        '/add': (_) => const AddBookScreen(),
      },
    );
  }
}
