import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/aba_widgets.dart';
import '../../widgets/payment_flow.dart';

/// Loan calculator: choose amount, months and rate → monthly payment.
class LoanCalculatorScreen extends StatefulWidget {
  const LoanCalculatorScreen({super.key});

  @override
  State<LoanCalculatorScreen> createState() => _LoanCalculatorScreenState();
}

class _LoanCalculatorScreenState extends State<LoanCalculatorScreen> {
  double _amount = 5000;
  double _months = 24;
  double _rate = 9.5; // % per year

  /// Standard loan formula: P × r / (1 − (1 + r)^−n), r = monthly rate.
  double get _monthly {
    final r = _rate / 100 / 12;
    final n = _months;
    return _amount * r / (1 - pow(1 + r, -n));
  }

  Widget _slider({
    required String label,
    required String value,
    required double current,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    final palette = AbaPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(context.tr(label), style: TextStyle(color: palette.text)),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.teal,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        Slider(
          value: current,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _monthly * _months;
    final interest = total - _amount;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Loans'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ServiceHeader(
            icon: Icons.calculate_outlined,
            color: AppColors.teal,
            title: 'Loan calculator',
            subtitle: 'See your monthly payment before you apply',
          ),
          const SizedBox(height: 20),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _slider(
                    label: 'Loan amount',
                    value: formatMoney(_amount, 'USD'),
                    current: _amount,
                    min: 500,
                    max: 50000,
                    divisions: 99,
                    onChanged: (v) => setState(() => _amount = v),
                  ),
                  _slider(
                    label: 'Months',
                    value: '${_months.round()}',
                    current: _months,
                    min: 6,
                    max: 60,
                    divisions: 9,
                    onChanged: (v) => setState(() => _months = v),
                  ),
                  _slider(
                    label: 'Interest rate (per year)',
                    value: '${_rate.toStringAsFixed(1)}%',
                    current: _rate,
                    min: 5,
                    max: 15,
                    divisions: 20,
                    onChanged: (v) => setState(() => _rate = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [AppColors.tealDark, AppColors.navyDark],
              ),
            ),
            child: Column(
              children: [
                Text(
                  context.tr('Monthly payment'),
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  formatMoney(_monthly, 'USD'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                children: [
                  InfoRow(
                    label: context.tr('Total interest'),
                    value: formatMoney(interest, 'USD'),
                  ),
                  InfoRow(
                    label: context.tr('Total to pay'),
                    value: formatMoney(total, 'USD'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                icon: const Icon(Icons.check_circle,
                    color: Colors.green, size: 48),
                title: Text(context.tr('Application sent')),
                content: Text(context.tr(
                  'Thank you! We received your application for {x}. '
                  'Our team will contact you within 2 working days.',
                  {'x': context.tr('Personal Loan')},
                )),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: Text(context.tr('OK')),
                  ),
                ],
              ),
            ),
            child: Text(context.tr('Apply for this loan')),
          ),
        ],
      ),
    );
  }
}
