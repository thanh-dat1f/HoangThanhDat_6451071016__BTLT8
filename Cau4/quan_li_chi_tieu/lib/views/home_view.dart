import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../controllers/expense_controller.dart';
import '../widgets/expense_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/empty_state_widget.dart';
import 'expense_form_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _ctrl = ExpenseController();
  List<ExpenseModel>         _expenses      = [];
  List<Map<String, dynamic>> _catTotals     = [];
  double                     _total         = 0;
  bool                       _loading       = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final expenses  = await _ctrl.getAll();
    final total     = await _ctrl.totalAmount();
    final catTotals = await _ctrl.totalByCategory();
    setState(() {
      _expenses  = expenses;
      _total     = total;
      _catTotals = catTotals;
      _loading   = false;
    });
  }

  Future<void> _delete(ExpenseModel e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa "${e.note}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) { await _ctrl.delete(e.id!); _load(); }
  }

  Future<void> _goForm({ExpenseModel? expense}) async {
    final r = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
          builder: (_) => ExpenseFormView(expense: expense)),
    );
    if (r == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('💰 Quản Lý Chi Tiêu')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SummaryCard(total: _total, categoryTotals: _catTotals),
                Expanded(
                  child: _expenses.isEmpty
                      ? const EmptyStateWidget(
                          icon: Icons.receipt_long,
                          message: 'Chưa có chi tiêu')
                      : ListView.builder(
                          itemCount: _expenses.length,
                          itemBuilder: (_, i) => ExpenseCard(
                            expense:  _expenses[i],
                            onEdit:   () => _goForm(expense: _expenses[i]),
                            onDelete: () => _delete(_expenses[i]),
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _goForm(),
        icon:  const Icon(Icons.add),
        label: const Text('Thêm chi tiêu'),
      ),
    );
  }
}