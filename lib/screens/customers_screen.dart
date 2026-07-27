import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../services/data_service.dart';
import '../services/app_theme.dart';
import '../widgets/common_widgets.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});
  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _data = DataService();
  final _searchCtrl = TextEditingController();
  List<Customer> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = _data.customers.toList()
      ..sort((a, b) => b.points.compareTo(a.points));
  }

  void _onSearch(String q) {
    setState(() {
      _filtered = _data.searchCustomers(q).toList()
        ..sort((a, b) => b.points.compareTo(a.points));
    });
  }

  Future<void> _delete(Customer c) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف ${c.name}؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف', style: TextStyle(color: AppTheme.red))),
        ],
      ),
    );
    if (confirm == true) {
      await _data.deleteCustomer(c.id);
      setState(() => _onSearch(_searchCtrl.text));
      if (mounted) showToast(context, 'تم حذف العميل');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: GoldCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle(icon: '👥', title: 'قائمة العملاء'),
            TextField(
              controller: _searchCtrl,
              onChanged: _onSearch,
              decoration: const InputDecoration(hintText: '🔍 ابحث بالكود أو الاسم أو الهاتف...'),
            ),
            const SizedBox(height: 12),
            if (_filtered.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: Column(children: [
                    Text('👤', style: TextStyle(fontSize: 48)),
                    SizedBox(height: 12),
                    Text('لا يوجد عملاء', style: TextStyle(color: AppTheme.textMuted)),
                  ]),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AppTheme.surface2),
                  dataRowColor: WidgetStateProperty.resolveWith((states) =>
                      states.contains(WidgetState.hovered)
                          ? AppTheme.surface2
                          : Colors.transparent),
                  columns: const [
                    DataColumn(label: Text('الكود', style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الاسم', style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('الهاتف', style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('النقاط', style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('تاريخ التسجيل', style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w700))),
                    DataColumn(label: Text('', style: TextStyle(color: AppTheme.textMuted))),
                  ],
                  rows: _filtered.map((c) => DataRow(cells: [
                    DataCell(CodeBadge(code: c.code, fontSize: 12)),
                    DataCell(Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                    DataCell(Text(c.phone, style: const TextStyle(color: AppTheme.textMuted))),
                    DataCell(Text('${c.points}',
                        style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.w800, fontSize: 16))),
                    DataCell(Text(
                      '${c.joinedAt.day}/${c.joinedAt.month}/${c.joinedAt.year}',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    )),
                    DataCell(IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppTheme.red),
                      onPressed: () => _delete(c),
                    )),
                  ])).toList(),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
