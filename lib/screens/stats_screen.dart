import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../widgets/common_widgets.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = DataService();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: [
            Expanded(
                child: StatCard(
                    value: '${data.totalCustomers}', label: 'إجمالي العملاء')),
            const SizedBox(width: 16),
            Expanded(
                child: StatCard(
                    value: '${data.totalPointsIssued}',
                    label: 'نقاط تم إصدارها')),
            const SizedBox(width: 16),
            Expanded(
                child: StatCard(
                    value: '${data.totalPointsRedeemed}',
                    label: 'نقاط تم صرفها')),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: StatCard(
                    value: '${data.topPoints}', label: 'أعلى رصيد نقاط')),
            const SizedBox(width: 16),
            Expanded(
                child: StatCard(
                    value: '${data.avgPoints}',
                    label: 'متوسط النقاط لكل عميل')),
            const SizedBox(width: 16),
            Expanded(
                child: StatCard(
                    value: '${data.totalTransactions}',
                    label: 'إجمالي المعاملات')),
          ]),
        ]),
      ),
    );
  }
}
