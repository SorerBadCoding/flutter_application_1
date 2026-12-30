import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/payment_flow.dart';

/// Take cash from an ATM without a card: you get a 6-digit code.
class CashToAtmScreen extends StatefulWidget {
  const CashToAtmScreen({super.key});

  @override
  State<CashToAtmScreen> createState() => _CashToAtmScreenState();
}

class _CashToAtmScreenState extends State<CashToAtmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  int _fromIndex = 0;

  Account get _from => accounts[_fromIndex];

  List<double> get _quick =>
      _from.currency == 'KHR' ? [40000, 100000, 200000, 400000] : [10, 20, 50, 100];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final amount = double.parse(_amountController.text.trim());

    final ok = await confirmWithPin(
      context,
      title: 'Confirm withdrawal',
      amount: amount,
      currency: _from.currency,
      rows: [('From', '${context.tr(_from.name)} • ${_from.number}')],
    );
    if (!ok || !mounted) return;

    final code = (100000 + Random().nextInt(900000)).toString();
    final validUntil = DateTime.now().add(const Duration(minutes: 30));

    finishPayment(
      context,
      from: _from,
      amount: amount,
      title: 'Cash to ATM',
      subtitle: 'ATM cash code',
      icon: Icons.local_atm,
      receiptTitle: 'Cash code created',
      extraRows: [
        ('Cash code', code),
        ('Valid until', formatTime(validUntil)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Cash to ATM'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const ServiceHeader(
              icon: Icons.local_atm,
              color: AppColors.teal,
              title: 'Cash to ATM',
              subtitle: 'Withdraw cash at any partner ATM without a card',
            ),
            const SizedBox(height: 20),
            AccountPicker(
              selected: _fromIndex,
              onChanged: (i) => setState(() {
                _fromIndex = i;
                _amountController.clear();
              }),
            ),
            const SizedBox(height: 8),
            QuickAmounts(
              amounts: _quick,
              currency: _from.currency,
              onPick: (a) => setState(() => _amountController.text =
                  a.toStringAsFixed(_from.currency == 'KHR' ? 0 : 2)),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: context.tr('Amount'),
                prefixText: _from.currency == 'KHR' ? '៛ ' : '\$ ',
              ),
              validator: (v) => validateAmount(context, v, _from),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: palette.subtext),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('The code works for 30 minutes'),
                    style: TextStyle(color: palette.subtext),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _create,
              child: Text(context.tr('Get cash code')),
            ),
          ],
        ),
      ),
    );
  }
}
