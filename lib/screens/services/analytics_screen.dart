import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/aba_widgets.dart';
import '../../widgets/spending_chart.dart';

/// Where your money went this month: daily chart + categories.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final now = DateTime.now();
    final today = now.day.clamp(1, dailySpending.length);
    final values = [
      for (var i = 0; i < dailySpending.length; i++)
        i < today ? dailySpending[i] : 0.0,
    ];
    final total = spendingCategories.fold<double>(0, (s, c) => s + c.$2);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Analytics'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
            decoration: BoxDecoration(
              color: palette.tile,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Spending in {month}',
                      {'month': monthName(context, now.month)}),
                  style: TextStyle(color: palette.subtext, fontSize: 16),
                ),
                Text(
                  formatMoney(total, 'USD'),
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 170,
                  child: SpendingChart(
                    values: values,
                    today: today,
                    barColor: AppColors.teal,
                    labelColor: palette.subtext,
                    gridColor: palette.divider,
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('By category'),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (final (name, amount, icon, color) in spendingCategories)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.15),
                            child: Icon(icon, color: color),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      context.tr(name),
                                      style: TextStyle(
                                        color: palette.text,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      formatMoney(amount, 'USD'),
                                      style: TextStyle(
                                        color: palette.text,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: amount / total,
                                    minHeight: 8,
                                    color: color,
                                    backgroundColor: palette.divider,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
