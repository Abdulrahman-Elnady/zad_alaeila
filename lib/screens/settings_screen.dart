import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../services/data_service.dart';
import '../services/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onSettingsSaved;
  const SettingsScreen({super.key, required this.onSettingsSaved});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _data = DataService();
  late TextEditingController _storeNameCtrl;
  late TextEditingController _prefixCtrl;
  late TextEditingController _ptsPerCtrl;
  late TextEditingController _ptValueCtrl;

  @override
  void initState() {
    super.initState();
    final s = _data.settings;
    _storeNameCtrl = TextEditingController(text: s.storeName);
    _prefixCtrl = TextEditingController(text: s.codePrefix);
    _ptsPerCtrl = TextEditingController(text: s.ptsPerUnit.toString());
    _ptValueCtrl = TextEditingController(text: s.ptValue.toString());
  }

  @override
  void dispose() {
    _storeNameCtrl.dispose();
    _prefixCtrl.dispose();
    _ptsPerCtrl.dispose();
    _ptValueCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = _data.settings;
    s.storeName = _storeNameCtrl.text.trim().isEmpty
        ? 'زاد العائلة'
        : _storeNameCtrl.text.trim();
    s.codePrefix = _prefixCtrl.text.trim().toUpperCase().isEmpty
        ? 'ZAD'
        : _prefixCtrl.text.trim().toUpperCase();
    s.ptsPerUnit = int.tryParse(_ptsPerCtrl.text) ?? 10;
    s.ptValue = double.tryParse(_ptValueCtrl.text) ?? 0.5;
    await _data.saveSettings(s);
    widget.onSettingsSaved();
    if (mounted) showToast(context, '✅ تم حفظ الإعدادات');
  }

  Future<void> _export() async {
    final json = _data.exportBackup();
    final dir = await getApplicationDocumentsDirectory();
    final date = DateTime.now();
    final fileName = 'زاد-العائلة-${date.year}-${date.month}-${date.day}.json';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(json);
    await Share.shareXFiles([XFile(file.path)],
        text: 'نسخة احتياطية - زاد العائلة');
  }

  Future<void> _import() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return;
    final file = File(result.files.single.path!);
    final content = await file.readAsString();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('تأكيد الاستيراد'),
        content: const Text('سيتم استبدال البيانات الحالية بالكامل. متابعة؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('متابعة',
                  style: TextStyle(color: AppTheme.green))),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _data.importBackup(content);
      if (mounted) showToast(context, '✅ تم الاستيراد بنجاح');
    } catch (_) {
      if (mounted) showToast(context, '❌ الملف غير صالح', isError: true);
    }
  }

  Widget _settingRow(String label, String hint, TextEditingController ctrl,
      {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600))),
          SizedBox(
            width: 160,
            child: TextField(
              controller: ctrl,
              keyboardType: keyboardType,
              textAlign: TextAlign.center,
              decoration: InputDecoration(hintText: hint),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Settings card
          GoldCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SectionTitle(icon: '⚙️', title: 'إعدادات البرنامج'),
                _settingRow('اسم المحل', 'زاد العائلة', _storeNameCtrl),
                _settingRow('بادئة الكود', 'ZAD', _prefixCtrl),
                _settingRow('نقطة لكل كم جنيه؟', '10', _ptsPerCtrl,
                    keyboardType: TextInputType.number),
                _settingRow('قيمة النقطة (جنيه)', '0.5', _ptValueCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true)),
                const SizedBox(height: 8),
                PrimaryButton(label: '💾 حفظ الإعدادات', onPressed: _save),
              ])),

          // Backup card
          GoldCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SectionTitle(icon: '🗂️', title: 'نسخة احتياطية'),
                const Text(
                  'احتفظ بنسخة من بيانات العملاء، أو رجّعها لو حصل أي مشكلة.',
                  style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: PrimaryButton(
                        label: '⬇️ تصدير نسخة احتياطية', onPressed: _export),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: '⬆️ استيراد نسخة احتياطية',
                      onPressed: _import,
                      color: AppTheme.green,
                      textColor: Colors.white,
                    ),
                  ),
                ]),
              ])),
        ]),
      ),
    );
  }
}
