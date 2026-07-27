import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/customer.dart';
import '../models/transaction.dart';
import '../models/app_settings.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  static const _customersKey = 'customers';
  static const _transactionsKey = 'transactions';
  static const _settingsKey = 'settings';

  final _uuid = const Uuid();

  List<Customer> _customers = [];
  List<Transaction> _transactions = [];
  AppSettings _settings = AppSettings();

  List<Customer> get customers => List.unmodifiable(_customers);
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  AppSettings get settings => _settings;

  // ── Load ──────────────────────────────────────────────────────────────────
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    final customersJson = prefs.getString(_customersKey);
    if (customersJson != null) {
      final list = jsonDecode(customersJson) as List;
      _customers = list.map((e) => Customer.fromJson(e)).toList();
    }

    final transactionsJson = prefs.getString(_transactionsKey);
    if (transactionsJson != null) {
      final list = jsonDecode(transactionsJson) as List;
      _transactions = list.map((e) => Transaction.fromJson(e)).toList();
    }

    final settingsJson = prefs.getString(_settingsKey);
    if (settingsJson != null) {
      _settings = AppSettings.fromJson(jsonDecode(settingsJson));
    }
  }

  // ── Save ──────────────────────────────────────────────────────────────────
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _customersKey, jsonEncode(_customers.map((c) => c.toJson()).toList()));
    await prefs.setString(_transactionsKey,
        jsonEncode(_transactions.map((t) => t.toJson()).toList()));
    await prefs.setString(_settingsKey, jsonEncode(_settings.toJson()));
  }

  // ── Customers ─────────────────────────────────────────────────────────────
  Future<Customer> addCustomer(String name, String phone) async {
    final code = _settings.generateCode();
    _settings.codeCounter++;
    final customer = Customer(
      id: _uuid.v4(),
      code: code,
      name: name,
      phone: phone,
      joinedAt: DateTime.now(),
    );
    _customers.add(customer);
    await _save();
    return customer;
  }

  Future<void> updateCustomer(Customer customer) async {
    final index = _customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      _customers[index] = customer;
      await _save();
    }
  }

  Future<void> deleteCustomer(String id) async {
    _customers.removeWhere((c) => c.id == id);
    await _save();
  }

  Customer? findCustomer(String query) {
    final q = query.toLowerCase().trim();
    try {
      return _customers.firstWhere((c) =>
          c.code.toLowerCase() == q ||
          c.phone == q ||
          c.name.toLowerCase() == q);
    } catch (_) {
      return null;
    }
  }

  List<Customer> searchCustomers(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return _customers;
    return _customers.where((c) =>
        c.code.toLowerCase().contains(q) ||
        c.name.toLowerCase().contains(q) ||
        c.phone.contains(q)).toList();
  }

  // ── Points ────────────────────────────────────────────────────────────────
  Future<Transaction> addPoints(Customer customer, double amount) async {
    final pts = (amount / _settings.ptsPerUnit).floor();
    customer.points += pts;
    await updateCustomer(customer);

    final tx = Transaction(
      id: _uuid.v4(),
      customerId: customer.id,
      customerName: customer.name,
      customerCode: customer.code,
      type: TransactionType.earn,
      points: pts,
      amount: amount,
      createdAt: DateTime.now(),
    );
    _transactions.insert(0, tx);
    await _save();
    return tx;
  }

  Future<Transaction> redeemPoints(Customer customer, int pts) async {
    final value = pts * _settings.ptValue;
    customer.points -= pts;
    await updateCustomer(customer);

    final tx = Transaction(
      id: _uuid.v4(),
      customerId: customer.id,
      customerName: customer.name,
      customerCode: customer.code,
      type: TransactionType.redeem,
      points: pts,
      amount: value,
      createdAt: DateTime.now(),
    );
    _transactions.insert(0, tx);
    await _save();
    return tx;
  }

  // ── Settings ──────────────────────────────────────────────────────────────
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
    await _save();
  }

  // ── Backup ────────────────────────────────────────────────────────────────
  String exportBackup() {
    return jsonEncode({
      'customers': _customers.map((c) => c.toJson()).toList(),
      'transactions': _transactions.map((t) => t.toJson()).toList(),
      'settings': _settings.toJson(),
      'exportedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> importBackup(String jsonStr) async {
    final data = jsonDecode(jsonStr);
    final customersList = data['customers'] as List;
    final transactionsList = data['transactions'] as List;

    _customers = customersList.map((e) => Customer.fromJson(e)).toList();
    _transactions =
        transactionsList.map((e) => Transaction.fromJson(e)).toList();
    if (data['settings'] != null) {
      _settings = AppSettings.fromJson(data['settings']);
    }
    await _save();
  }

  // ── Stats ─────────────────────────────────────────────────────────────────
  int get totalCustomers => _customers.length;
  int get totalPointsIssued => _transactions
      .where((t) => t.type == TransactionType.earn)
      .fold(0, (sum, t) => sum + t.points);
  int get totalPointsRedeemed => _transactions
      .where((t) => t.type == TransactionType.redeem)
      .fold(0, (sum, t) => sum + t.points);
  int get totalTransactions => _transactions.length;
  int get topPoints =>
      _customers.isEmpty ? 0 : _customers.map((c) => c.points).reduce((a, b) => a > b ? a : b);
  int get avgPoints => _customers.isEmpty
      ? 0
      : (_customers.fold(0, (sum, c) => sum + c.points) / _customers.length).round();
}
