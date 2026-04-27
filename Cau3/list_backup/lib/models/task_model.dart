class TaskModel {
  int?   id;
  String title;
  bool   isDone;

  TaskModel({this.id, required this.title, this.isDone = false});

  factory TaskModel.fromMap(Map<String, dynamic> m) => TaskModel(
    id:     m['id'],
    title:  m['title'],
    isDone: m['isDone'] == 1,
  );

  Map<String, dynamic> toMap() =>
      {'id': id, 'title': title, 'isDone': isDone ? 1 : 0};

  // JSON (không có id – dùng cho import/export)
  Map<String, dynamic> toJson() => {'title': title, 'isDone': isDone};

  factory TaskModel.fromJson(Map<String, dynamic> j) =>
      TaskModel(title: j['title'], isDone: j['isDone'] ?? false);

  TaskModel copyWith({int? id, String? title, bool? isDone}) => TaskModel(
    id:     id     ?? this.id,
    title:  title  ?? this.title,
    isDone: isDone ?? this.isDone,
  );
}