class StudentModel {
  int?   id;
  String name;
  StudentModel({this.id, required this.name});
  factory StudentModel.fromMap(Map<String, dynamic> m) =>
      StudentModel(id: m['id'], name: m['name']);
  Map<String, dynamic> toMap() => {'id': id, 'name': name};
}