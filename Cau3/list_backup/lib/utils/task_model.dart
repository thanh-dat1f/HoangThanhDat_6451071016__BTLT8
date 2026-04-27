class TaskModel {
  int? id;
  String title;
  bool isDone;

  TaskModel({
    this.id,
    required this.title,
    this.isDone = false,
  });

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      isDone: map['isDone'] == 1 || map['isDone'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isDone': isDone ? 1 : 0,
      };

  // Chuyển sang JSON (không có id để import lại)
  Map<String, dynamic> toJson() => {
        'title': title,
        'isDone': isDone,
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      title: json['title'],
      isDone: json['isDone'] ?? false,
    );
  }

  TaskModel copyWith({int? id, String? title, bool? isDone}) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }
}