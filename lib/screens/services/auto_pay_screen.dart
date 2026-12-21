import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';

/// Scheduled monthly payments you can switch on or off.
class AutoPayScreen extends StatefulWidget {
  const AutoPayScreen({super.key});

  @override
  State<AutoPayScreen> createState() => _AutoPayScreenState();
}

class _AutoPayScreenState extends State<AutoPayScreen> {
  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final monthlyTotal = autoPayments
        .where((p) => p.enabled)
        .fold<double>(0, (sum, p) => sum + p.amount);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Auto payments'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.event_repeat, color: AppColors.teal),
              title: Text(context.tr('Paid automatically each month')),
              trailing: Text(
                formatMoney(monthlyTotal, 'USD'),
                style: const TextStyle(
                  color: AppColors.teal,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final p in autoPayments)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: SwitchListTile(
                secondary: CircleAvatar(
                  backgroundColor: AppColors.teal.withValues(alpha: 0.15),
                  child: Icon(p.icon, color: AppColors.teal),
                ),
                title: Text(
                  context.tr(p.name),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${formatMoney(p.amount, 'USD')} • '
                  '${context.tr('Every month on day {d}', {'d': '${p.dayOfMonth}'})}',
                  style: TextStyle(color: palette.subtext),
                ),
                value: p.enabled,
                onChanged: (v) => setState(() => p.enabled = v),
              ),
            ),
        ],
      ),
    );
  }
}
