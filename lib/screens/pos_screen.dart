import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../services/data_service.dart';
import '../services/app_theme.dart';
import '../widgets/common_widgets.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});
  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _data = DataService();
  final _searchCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _redeemCtrl = TextEditingController();
  final _newNameCtrl = TextEditingController();
  final _newPhoneCtrl = TextEditingController();

  Customer? _selected;
  List<Customer> _suggestions = [];
  bool _showSuggestions = false;
  int _ptsPreview = 0;
  double _redeemPreview = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _amountCtrl.dispose();
    _redeemCtrl.dispose();
    _newNameCtrl.dispose();
    _newPhoneCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String q) {
    if (q.trim().isEmpty) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }
    setState(() {
      _suggestions = _data.searchCustomers(q).take(6).toList();
      _showSuggestions = _suggestions.isNotEmpty;
    });
  }

  void _selectCustomer(Customer c) {
    setState(() {
      _selected = c;
      _suggestions = [];
      _showSuggestions = false;
      _searchCtrl.text = '${c.code} — ${c.name}';
    });
  }

  void _clearSelection() {
    setState(() {
      _selected = null;
      _searchCtrl.clear();
      _amountCtrl.clear();
      _redeemCtrl.clear();
      _ptsPreview = 0;
      _redeemPreview = 0;
    });
  }

  Future<void> _addPoints() async {
    if (_selected == null) {
      showToast(context, 'اختر عميل أولاً', isError: true);
      return;
    }
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    if (amount <= 0) {
      showToast(context, 'ادخل قيمة المشتريات', isError: true);
      return;
    }
    await _data.addPoints(_selected!, amount);
    final updated = _data.customers.firstWhere((c) => c.id == _selected!.id);
    setState(() {
      _selected = updated;
      _amountCtrl.clear();
      _ptsPreview = 0;
    });
    if (mounted) {
      showToast(context, '✅ تم إضافة $_ptsPreview نقطة لـ ${_selected!.name}');
    }
  }

  Future<void> _redeemPoints() async {
    if (_selected == null) {
      showToast(context, 'اختر عميل أولاً', isError: true);
      return;
    }
    final pts = int.tryParse(_redeemCtrl.text) ?? 0;
    if (pts <= 0) {
      showToast(context, 'ادخل عدد النقاط', isError: true);
      return;
    }
    if (_selected!.points < pts) {
      showToast(context, 'النقاط غير كافية', isError: true);
      return;
    }
    final val = (pts * _data.settings.ptValue).toStringAsFixed(2);
    await _data.redeemPoints(_selected!, pts);
    final updated = _data.customers.firstWhere((c) => c.id == _selected!.id);
    setState(() {
      _selected = updated;
      _redeemCtrl.clear();
      _redeemPreview = 0;
    });
    if (mounted) showToast(context, '🎁 تم صرف $pts نقطة ($val جنيه خصم)');
  }

  Future<void> _register() async {
    final name = _newNameCtrl.text.trim();
    final phone = _newPhoneCtrl.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      showToast(context, 'ادخل الاسم والهاتف', isError: true);
      return;
    }
    if (phone.length < 10) {
      showToast(context, 'رقم هاتف غير صحيح', isError: true);
      return;
    }
    if (_data.customers.any((c) => c.phone == phone)) {
      showToast(context, 'العميل موجود بالفعل', isError: true);
      return;
    }
    final c = await _data.addCustomer(name, phone);
    setState(() {
      _newNameCtrl.clear();
      _newPhoneCtrl.clear();
    });
    if (mounted) showToast(context, '✅ تم تسجيل $name — كوده: ${c.code}');
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Left column ──────────────────────────────────────────────────
            Expanded(
              child: Column(children: [
                // Search
                GoldCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const SectionTitle(icon: '🔍', title: 'البحث عن عميل'),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: _onSearch,
                        decoration: const InputDecoration(
                            hintText: 'ابحث بالكود أو الاسم أو الهاتف...'),
                      ),
                      if (_showSuggestions)
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.surface3,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppTheme.gold.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            children: _suggestions
                                .map((c) => ListTile(
                                      leading:
                                          CodeBadge(code: c.code, fontSize: 12),
                                      title: Text(c.name),
                                      subtitle: Text(c.phone,
                                          style: const TextStyle(
                                              color: AppTheme.textMuted)),
                                      onTap: () => _selectCustomer(c),
                                    ))
                                .toList(),
                          ),
                        ),
                      if (_selected != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surface2,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: AppTheme.gold.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(_selected!.name,
                                                style: const TextStyle(
                                                    fontSize: 20,
                                                    fontWeight:
                                                        FontWeight.w800)),
                                            Text(_selected!.phone,
                                                style: const TextStyle(
                                                    color: AppTheme.textMuted,
                                                    fontSize: 13)),
                                          ]),
                                      Column(children: [
                                        const Text('كود العميل',
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: AppTheme.textMuted)),
                                        const SizedBox(height: 4),
                                        CodeBadge(code: _selected!.code),
                                      ]),
                                    ]),
                                const SizedBox(height: 12),
                                PointsBadge(points: _selected!.points),
                                const SizedBox(height: 8),
                                TextButton(
                                    onPressed: _clearSelection,
                                    child: const Text('✖ إلغاء الاختيار',
                                        style: TextStyle(
                                            color: AppTheme.textMuted,
                                            fontSize: 12))),
                              ]),
                        ),
                      ],
                    ])),

                // Add points
                GoldCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const SectionTitle(icon: '➕', title: 'إضافة نقاط'),
                      TextField(
                        controller: _amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            hintText: 'قيمة المشتريات (جنيه)'),
                        onChanged: (v) {
                          final amount = double.tryParse(v) ?? 0;
                          setState(() => _ptsPreview =
                              (amount / _data.settings.ptsPerUnit).floor());
                        },
                      ),
                      Container(
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                            color: AppTheme.surface2,
                            borderRadius: BorderRadius.circular(12)),
                        child: Row(children: [
                          const Text('النقاط المكتسبة: ',
                              style: TextStyle(color: AppTheme.textMuted)),
                          Text('$_ptsPreview نقطة',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.gold)),
                        ]),
                      ),
                      PrimaryButton(
                          label: '✅ تسجيل الشراء', onPressed: _addPoints),
                    ])),
              ]),
            ),

            const SizedBox(width: 20),

            // ── Right column ─────────────────────────────────────────────────
            Expanded(
              child: Column(children: [
                // Register
                GoldCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const SectionTitle(icon: '🆕', title: 'تسجيل عميل جديد'),
                      TextField(
                          controller: _newNameCtrl,
                          decoration:
                              const InputDecoration(hintText: 'اسم العميل')),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _newPhoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(hintText: '01XXXXXXXXX'),
                      ),
                      const SizedBox(height: 8),
                      PrimaryButton(label: '📝 تسجيل', onPressed: _register),
                    ])),

                // Redeem
                GoldCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const SectionTitle(icon: '🎁', title: 'صرف نقاط'),
                      const Text('يمكن صرف النقاط كخصم على المشتريات',
                          style: TextStyle(
                              fontSize: 13, color: AppTheme.textMuted)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.red.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppTheme.red.withValues(alpha: 0.25)),
                        ),
                        child: Column(children: [
                          TextField(
                            controller: _redeemCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                                hintText: 'عدد النقاط للصرف'),
                            onChanged: (v) {
                              final pts = int.tryParse(v) ?? 0;
                              setState(() => _redeemPreview =
                                  pts * _data.settings.ptValue);
                            },
                          ),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Text('تساوي خصم: ',
                                style: TextStyle(color: AppTheme.textMuted)),
                            Text('${_redeemPreview.toStringAsFixed(2)} جنيه',
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.red)),
                          ]),
                          const SizedBox(height: 12),
                          PrimaryButton(
                            label: '🎁 صرف النقاط',
                            onPressed: _redeemPoints,
                            color: AppTheme.red,
                            textColor: Colors.white,
                          ),
                        ]),
                      ),
                    ])),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
