import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../models/category_model.dart';
import '../controllers/expense_controller.dart';

class ExpenseFormView extends StatefulWidget {
  final ExpenseModel? expense;
  const ExpenseFormView({super.key, this.expense});
  @override
  State<ExpenseFormView> createState() => _ExpenseFormViewState();
}

class _ExpenseFormViewState extends State<ExpenseFormView> {
  final _formKey     = GlobalKey<FormState>();
  final _amountCtrl  = TextEditingController();
  final _noteCtrl    = TextEditingController();
  final _ctrl        = ExpenseController();

  List<CategoryModel> _cats = [];
  CategoryModel?      _selCat;
  bool _loading = false;
  bool get _isEdit => widget.expense != null;

  @override
  void initState() {
    super.initState();
    _loadCats();
    if (_isEdit) {
      _amountCtrl.text = widget.expense!.amount.toStringAsFixed(0);
      _noteCtrl.text   = widget.expense!.note;
    }
  }

  Future<void> _loadCats() async {
    final cats = await _ctrl.getCategories();
    setState(() {
      _cats = cats;
      if (_isEdit) {
        _selCat = cats.firstWhere(
            (c) => c.id == widget.expense!.categoryId,
            orElse: () => cats.first);
      } else if (cats.isNotEmpty) {
        _selCat = cats.first;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _selCat == null) return;
    setState(() => _loading = true);
    try {
      if (_isEdit) {
        await _ctrl.update(widget.expense!.copyWith(
          amount:     double.parse(_amountCtrl.text),
          note:       _noteCtrl.text,
          categoryId: _selCat!.id,
        ));
      } else {
        await _ctrl.add(
            double.parse(_amountCtrl.text), _noteCtrl.text, _selCat!.id!);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_isEdit ? 'Sửa chi tiêu' : 'Thêm chi tiêu')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Số tiền (đ) *',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Nhập số tiền';
                        if (double.tryParse(v) == null) return 'Không hợp lệ';
                        if (double.parse(v) <= 0) return 'Phải > 0';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteCtrl,
                      decoration: InputDecoration(
                        labelText: 'Ghi chú *',
                        prefixIcon: const Icon(Icons.notes),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      validator: (v) =>
                          v!.trim().isEmpty ? 'Nhập ghi chú' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<CategoryModel>(
                      value: _selCat,
                      decoration: InputDecoration(
                        labelText: 'Danh mục',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      items: _cats
                          .map((c) => DropdownMenuItem(
                              value: c, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _selCat = v),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          _isEdit ? 'Cập nhật' : 'Thêm mới',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}