import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/data_service.dart';
import '../services/app_theme.dart';
import '../widgets/common_widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final transactions = DataService().transactions;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: GoldCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle(icon: '📋', title: 'سجل المعاملات'),
            if (transactions.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: Column(children: [
                    Text('📋', style: TextStyle(fontSize: 48)),
                    SizedBox(height: 12),
                    Text('لا يوجد معاملات بعد',
                        style: TextStyle(color: AppTheme.textMuted)),
                  ]),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.take(60).length,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white10, height: 1),
                itemBuilder: (_, i) {
                  final tx = transactions[i];
                  final isEarn = tx.type == TransactionType.earn;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isEarn
                            ? AppTheme.green.withValues(alpha: 0.15)
                            : AppTheme.red.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(isEarn ? '⬆️' : '🎁',
                            style: const TextStyle(fontSize: 18)),
                      ),
                    ),
                    title: Row(children: [
                      CodeBadge(code: tx.customerCode, fontSize: 11),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${tx.customerName} — ${isEarn ? 'مشتريات ${tx.amount.toStringAsFixed(0)} جنيه' : 'صرف ${tx.amount.toStringAsFixed(2)} جنيه'}',
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ]),
                    subtitle: Text(
                      '${tx.createdAt.day}/${tx.createdAt.month}/${tx.createdAt.year} ${tx.createdAt.hour}:${tx.createdAt.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 12),
                    ),
                    trailing: Text(
                      '${isEarn ? '+' : '-'}${tx.points} نقطة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: isEarn ? AppTheme.green : AppTheme.red,
                      ),
                    ),
                  );
                },
              ),
          ]),
        ),
      ),
    );
  }
}
