import 'package:flutter/material.dart';
import '../models/todo_model.dart';

class AddEditTodoPage extends StatefulWidget {
  final TodoModel? todo;

  const AddEditTodoPage({super.key, this.todo});

  @override
  State<AddEditTodoPage> createState() => _AddEditTodoPageState();
}

class _AddEditTodoPageState extends State<AddEditTodoPage> {
  TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.todo != null) {
      controller.text = widget.todo!.title;
    }
  }

  void saveTodo() {
    if (controller.text.isEmpty) return;

    Navigator.pop(
      context,
      TodoModel(
        title: controller.text,
        isDone: widget.todo?.isDone ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.todo == null ? "Tambah Todo" : "Edit Todo"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: "Judul Todo",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveTodo,
              child: const Text("Simpan"),
            )
          ],
        ),
      ),
    );
  }
}
