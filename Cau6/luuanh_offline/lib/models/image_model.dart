class ImageModel {
  int?   id;
  String path;
  String? title;
  String? createdAt;

  ImageModel({this.id, required this.path, this.title, this.createdAt});

  factory ImageModel.fromMap(Map<String, dynamic> m) => ImageModel(
        id:        m['id'],
        path:      m['path'],
        title:     m['title'],
        createdAt: m['createdAt'],
      );

  Map<String, dynamic> toMap() =>
      {'id': id, 'path': path, 'title': title, 'createdAt': createdAt};
}