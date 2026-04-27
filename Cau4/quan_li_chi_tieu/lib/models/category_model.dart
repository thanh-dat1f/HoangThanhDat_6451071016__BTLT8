class CategoryModel {
  int?   id;
  String name;
  CategoryModel({this.id, required this.name});
  factory CategoryModel.fromMap(Map<String, dynamic> m) =>
      CategoryModel(id: m['id'], name: m['name']);
  Map<String, dynamic> toMap() => {'id': id, 'name': name};
  @override String toString() => name;
}