import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/data_service.dart';
import 'services/app_theme.dart';
import 'screens/pos_screen.dart';
import 'screens/customers_screen.dart';
import 'screens/history_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Allow all orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Load saved data
  await DataService().load();

  runApp(const ZadAlAeilaApp());
}

class ZadAlAeilaApp extends StatelessWidget {
  const ZadAlAeilaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'زاد العائلة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _storeName = DataService().settings.storeName;

  final _tabs = const [
    _TabItem(icon: '🛒', label: 'نقطة البيع'),
    _TabItem(icon: '👥', label: 'العملاء'),
    _TabItem(icon: '📋', label: 'السجل'),
    _TabItem(icon: '📊', label: 'الإحصائيات'),
    _TabItem(icon: '⚙️', label: 'الإعدادات'),
  ];

  Widget _buildScreen(int index) {
    switch (index) {
      case 0:
        return const PosScreen();
      case 1:
        return const CustomersScreen();
      case 2:
        return const HistoryScreen();
      case 3:
        return const StatsScreen();
      case 4:
        return SettingsScreen(onSettingsSaved: () {
          setState(() => _storeName = DataService().settings.storeName);
        });
      default:
        return const PosScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = DataService();
    final totalPoints = data.customers.fold(0, (sum, c) => sum + c.points);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          body: Column(children: [
            // ── Header ──────────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(bottom: BorderSide(color: Colors.white10)),
              ),
              child: Row(children: [
                // Logo
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.gold, AppTheme.goldDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.gold.withValues(alpha: 0.4),
                          blurRadius: 12)
                    ],
                  ),
                  child: const Center(
                      child: Text('🛒', style: TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_storeName,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textColor)),
                  const Text('⭐ برنامج نقاط المكافآت',
                      style: TextStyle(fontSize: 12, color: AppTheme.gold)),
                ]),
                const Spacer(),
                // Stats pills
                _StatPill(value: '${data.totalCustomers}', label: 'عميل مسجّل'),
                const SizedBox(width: 12),
                _StatPill(value: '$totalPoints', label: 'إجمالي النقاط'),
              ]),
            ),

            // ── Tab Bar ─────────────────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: List.generate(_tabs.length, (i) {
                  final isActive = _currentIndex == i;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _currentIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          gradient: isActive
                              ? const LinearGradient(
                                  colors: [AppTheme.gold, AppTheme.goldDark],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                      color:
                                          AppTheme.gold.withValues(alpha: 0.35),
                                      blurRadius: 12)
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_tabs[i].icon,
                                style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Text(_tabs[i].label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? Colors.black
                                      : AppTheme.textMuted,
                                )),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // ── Content ─────────────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                child: _buildScreen(_currentIndex),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _TabItem {
  final String icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}

class _StatPill extends StatelessWidget {
  final String value;
  final String label;
  const _StatPill({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.gold)),
          Text(label,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        ]),
      );
}
