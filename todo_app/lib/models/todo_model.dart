class TodoModel {
  String title;
  bool isDone;

  TodoModel({
    required this.title,
    this.isDone = false,
  });

  // Convert object to Map
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isDone': isDone,
    };
  }

  // Convert Map to object
  factory TodoModel.fromMap(Map<String, dynamic> map) {
    return TodoModel(
      title: map['title'],
      isDone: map['isDone'],
    );
  }
}
