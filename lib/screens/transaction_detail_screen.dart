import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/aba_widgets.dart';

/// Full details of one transaction (opened from the Transactions tab).
class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key, required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final t = transaction;
    final isOut = t.amount < 0;
    final color = isOut ? AppColors.red : AppColors.green;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Transaction details'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFF1F5F8B),
              child: Icon(t.icon, size: 40, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            transactionTitle(context, t),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.text,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${isOut ? '-' : '+'}${formatMoney(t.amount, t.currency)}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: const Icon(Icons.check_circle, color: AppColors.green),
              label: Text(context.tr('Completed')),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                children: [
                  InfoRow(
                    label: context.tr('Type'),
                    value: context.tr(isOut ? 'Money out' : 'Money in'),
                    valueColor: color,
                  ),
                  InfoRow(
                    label: context.tr('Description'),
                    value: context.tr(t.subtitle),
                  ),
                  InfoRow(label: context.tr('Date'), value: formatDate(t.date)),
                  InfoRow(
                    label: context.tr('Reference'),
                    value: t.referenceNumber,
                  ),
                  InfoRow(
                    label: context.tr('Status'),
                    value: context.tr('Completed'),
                    valueColor: AppColors.green,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
