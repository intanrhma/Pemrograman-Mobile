import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_model.dart';
import 'add_edit_todo_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<TodoModel> todos = [];
  String filter = "all"; // all / done / undone

  @override
  void initState() {
    super.initState();
    loadTodos();
  }

  // Load data dari SharedPreferences
  Future<void> loadTodos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? saved = prefs.getString("todos");

    if (saved != null) {
      List decoded = jsonDecode(saved);
      setState(() {
        todos = decoded.map((e) => TodoModel.fromMap(e)).toList();
      });
    }
  }

  // Simpan data ke SharedPreferences
  Future<void> saveTodos() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List mapped = todos.map((e) => e.toMap()).toList();
    prefs.setString("todos", jsonEncode(mapped));
  }

  // Filtered list
  List<TodoModel> get filteredList {
    if (filter == "done") {
      return todos.where((t) => t.isDone).toList();
    } else if (filter == "undone") {
      return todos.where((t) => !t.isDone).toList();
    }
    return todos;
  }

  // Hapus todo
  void deleteItem(int index) {
    setState(() {
      todos.removeAt(index);
    });
    saveTodos();
  }

  // Toggle selesai
  void toggleDone(int index) {
    setState(() {
      filteredList[index].isDone = !filteredList[index].isDone;
    });
    saveTodos();
  }

  // Edit item
  void editItem(int index) async {
    final updatedTodo = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditTodoPage(todo: filteredList[index]),
      ),
    );

    if (updatedTodo != null) {
      int originalIndex = todos.indexOf(filteredList[index]);
      setState(() {
        todos[originalIndex] = updatedTodo;
      });
      saveTodos();
    }
  }

  // Tambah item baru
  void addNewTodo() async {
    final newTodo = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddEditTodoPage(),
      ),
    );

    if (newTodo != null) {
      setState(() {
        todos.add(newTodo);
      });
      saveTodos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Todo List"),
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              setState(() {
                filter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: "all",
                child: Text("Semua"),
              ),
              const PopupMenuItem(
                value: "done",
                child: Text("Selesai"),
              ),
              const PopupMenuItem(
                value: "undone",
                child: Text("Belum Selesai"),
              ),
            ],
          )
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addNewTodo,
        child: const Icon(Icons.add),
      ),

      body: filteredList.isEmpty
          ? const Center(
              child: Text("Belum ada todo"),
            )
          : ListView.builder(
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final item = filteredList[index];

                return ListTile(
                  leading: Checkbox(
                    value: item.isDone,
                    onChanged: (_) {
                      toggleDone(index);
                    },
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      decoration:
                          item.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => editItem(index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => deleteItem(index),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
