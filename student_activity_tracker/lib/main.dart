import 'package:flutter/material.dart';
import 'home_page.dart';

void main() {
  runApp(const StudentActivityApp());
}

class StudentActivityApp extends StatelessWidget {
  const StudentActivityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Activity Tracker',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
