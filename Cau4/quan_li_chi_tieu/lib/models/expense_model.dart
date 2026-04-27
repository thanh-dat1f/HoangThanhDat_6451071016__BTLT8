class ExpenseModel {
  int?   id;
  double amount;
  String note;
  int    categoryId;
  String? categoryName;

  ExpenseModel({
    this.id,
    required this.amount,
    required this.note,
    required this.categoryId,
    this.categoryName,
  });

  factory ExpenseModel.fromMap(Map<String, dynamic> m) => ExpenseModel(
        id:           m['id'],
        amount:       (m['amount'] as num).toDouble(),
        note:         m['note'],
        categoryId:   m['categoryId'],
        categoryName: m['categoryName'],
      );

  Map<String, dynamic> toMap() =>
      {'id': id, 'amount': amount, 'note': note, 'categoryId': categoryId};

  ExpenseModel copyWith({
    int? id, double? amount, String? note,
    int? categoryId, String? categoryName,
  }) =>
      ExpenseModel(
        id:           id           ?? this.id,
        amount:       amount       ?? this.amount,
        note:         note         ?? this.note,
        categoryId:   categoryId   ?? this.categoryId,
        categoryName: categoryName ?? this.categoryName,
      );
}