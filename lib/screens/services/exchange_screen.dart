import 'package:flutter/material.dart';

import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';

/// Exchange rate table + currency calculator.
class ExchangeScreen extends StatefulWidget {
  const ExchangeScreen({super.key});

  @override
  State<ExchangeScreen> createState() => _ExchangeScreenState();
}

class _ExchangeScreenState extends State<ExchangeScreen> {
  final _amountController = TextEditingController(text: '100');
  String _from = 'USD';
  String _to = 'KHR';

  static final _currencies = ['KHR', ...exchangeRates.keys];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String _format(double value, String currency) {
    final decimals = currency == 'KHR' || currency == 'JPY' ? 0 : 2;
    final parts = value.toStringAsFixed(decimals).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return parts.length > 1 ? '$whole.${parts[1]}' : whole;
  }

  Widget _currencyButton(String value, ValueChanged<String> onChanged) {
    return PopupMenuButton<String>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final c in _currencies) PopupMenuItem(value: c, child: Text(c)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.teal.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final amount = double.tryParse(_amountController.text) ?? 0;
    final result = convertCurrency(amount, _from, _to);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Exchange'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Calculator
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            labelText: context.tr('Amount'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _currencyButton(
                          _from, (c) => setState(() => _from = c)),
                    ],
                  ),
                  Center(
                    child: IconButton.filledTonal(
                      onPressed: () => setState(() {
                        final t = _from;
                        _from = _to;
                        _to = t;
                      }),
                      icon: const Icon(Icons.swap_vert),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _format(result, _to),
                          style: const TextStyle(
                            color: AppColors.teal,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _currencyButton(_to, (c) => setState(() => _to = c)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Rate table
          Text(
            context.tr('Exchange rates (KHR)'),
            style: TextStyle(
              color: palette.text,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(1.2),
                  1: FlexColumnWidth(),
                  2: FlexColumnWidth(),
                },
                children: [
                  _row(
                    [
                      context.tr('Currency'),
                      context.tr('Buy'),
                      context.tr('Sell'),
                    ],
                    bold: true,
                    color: palette.subtext,
                  ),
                  for (final entry in exchangeRates.entries)
                    _row(
                      [
                        entry.key,
                        _format(entry.value.$1, 'USD'),
                        _format(entry.value.$2, 'USD'),
                      ],
                      color: palette.text,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('Demo rates, not live'),
            style: TextStyle(color: palette.subtext),
          ),
        ],
      ),
    );
  }

  TableRow _row(List<String> cells, {bool bold = false, Color? color}) {
    return TableRow(
      children: [
        for (final c in cells)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              c,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}
