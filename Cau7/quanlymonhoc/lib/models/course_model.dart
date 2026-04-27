class CourseModel {
  int?   id;
  String name;
  CourseModel({this.id, required this.name});
  factory CourseModel.fromMap(Map<String, dynamic> m) =>
      CourseModel(id: m['id'], name: m['name']);
  Map<String, dynamic> toMap() => {'id': id, 'name': name};
  @override String toString() => name;
}