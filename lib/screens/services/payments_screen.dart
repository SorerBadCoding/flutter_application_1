import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/aba_widgets.dart';
import '../../widgets/payment_flow.dart';

Future<void> openPayBill(
  BuildContext context,
  Biller biller, {
  double? amount,
}) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => PayBillScreen(biller: biller, initialAmount: amount),
    ),
  );
}

/// A list of billers grouped by section. Used for Payments and Government.
class BillerListScreen extends StatelessWidget {
  const BillerListScreen({
    super.key,
    required this.title,
    required this.groups,
  });

  final String title;
  final Map<String, List<Biller>> groups;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(title))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          for (final group in groups.entries) ...[
            SectionTitle(group.key),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (final biller in group.value)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: biller.color.withValues(alpha: 0.15),
                        child: Icon(biller.icon, color: biller.color),
                      ),
                      title: Text(context.tr(biller.name)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openPayBill(context, biller),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pay one bill: customer ID + amount → PIN → receipt.
class PayBillScreen extends StatefulWidget {
  const PayBillScreen({super.key, required this.biller, this.initialAmount});

  final Biller biller;
  final double? initialAmount;

  @override
  State<PayBillScreen> createState() => _PayBillScreenState();
}

class _PayBillScreenState extends State<PayBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  late final _amountController = TextEditingController(
    text: widget.initialAmount?.toStringAsFixed(2) ?? '',
  );
  int _fromIndex = 0;

  Account get _from => accounts[_fromIndex];
  bool get _isPhone => widget.biller.fieldLabel == 'Phone number';

  @override
  void dispose() {
    _idController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final biller = widget.biller;
    final amount = double.parse(_amountController.text.trim());
    final id = _idController.text.trim();

    final ok = await confirmWithPin(
      context,
      title: 'Confirm payment',
      amount: amount,
      currency: _from.currency,
      rows: [
        ('Biller', context.tr(biller.name)),
        (biller.fieldLabel, id),
        ('From', '${context.tr(_from.name)} • ${_from.number}'),
      ],
    );
    if (!ok || !mounted) return;

    finishPayment(
      context,
      from: _from,
      amount: amount,
      title: biller.name,
      subtitle: id,
      icon: biller.icon,
      receiptTitle: 'Payment successful',
      extraRows: [(biller.fieldLabel, id)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final biller = widget.biller;
    final palette = AbaPalette.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Payments'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ServiceHeader(
              icon: biller.icon,
              color: biller.color,
              title: biller.name,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _idController,
              keyboardType: _isPhone ? TextInputType.phone : TextInputType.text,
              decoration: InputDecoration(
                labelText: context.tr(biller.fieldLabel),
                prefixIcon: Icon(_isPhone ? Icons.phone : Icons.tag),
              ),
              validator: (v) => (v == null || v.trim().length < 4)
                  ? context.tr('Please fill in this field')
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('From'),
              style: TextStyle(
                color: palette.text,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            AccountPicker(
              selected: _fromIndex,
              onChanged: (i) => setState(() => _fromIndex = i),
            ),
            const SizedBox(height: 8),
            if (biller.quickAmounts.isNotEmpty && _from.currency == 'USD') ...[
              QuickAmounts(
                amounts: biller.quickAmounts,
                currency: 'USD',
                onPick: (a) => setState(
                    () => _amountController.text = a.toStringAsFixed(2)),
              ),
              const SizedBox(height: 12),
            ],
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
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _pay,
              child: Text(context.tr('Pay now')),
            ),
          ],
        ),
      ),
    );
  }
}
