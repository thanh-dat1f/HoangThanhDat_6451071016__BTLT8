class WordModel {
  int?   id;
  String word;
  String meaning;

  WordModel({this.id, required this.word, required this.meaning});

  factory WordModel.fromMap(Map<String, dynamic> m) =>
      WordModel(id: m['id'], word: m['word'], meaning: m['meaning']);

  Map<String, dynamic> toMap() =>
      {'id': id, 'word': word, 'meaning': meaning};

  factory WordModel.fromJson(Map<String, dynamic> j) =>
      WordModel(word: j['word'], meaning: j['meaning']);
}