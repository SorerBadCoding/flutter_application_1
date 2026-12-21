import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/payment_flow.dart';

/// ABA Merchants: shops that accept ABA, some with deals.
class MerchantsScreen extends StatelessWidget {
  const MerchantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('ABA Merchants'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final m in merchants)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: m.color.withValues(alpha: 0.15),
                  child: Icon(m.icon, color: m.color),
                ),
                title: Text(
                  m.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(context.tr(m.category)),
                trailing: m.deal == null
                    ? const Icon(Icons.chevron_right)
                    : Chip(
                        label: Text(
                          context.tr(m.deal!),
                          style: const TextStyle(
                            color: AppColors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PayMerchantScreen(merchant: m),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Pay a shop (after ABA Scan or from the merchant list).
class PayMerchantScreen extends StatefulWidget {
  const PayMerchantScreen({super.key, required this.merchant});

  final Merchant merchant;

  @override
  State<PayMerchantScreen> createState() => _PayMerchantScreenState();
}

class _PayMerchantScreenState extends State<PayMerchantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  int _fromIndex = 0;

  Account get _from => accounts[_fromIndex];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final amount = double.parse(_amountController.text.trim());
    final m = widget.merchant;

    final ok = await confirmWithPin(
      context,
      title: 'Confirm payment',
      amount: amount,
      currency: _from.currency,
      rows: [
        ('To', m.name),
        ('From', '${context.tr(_from.name)} • ${_from.number}'),
      ],
    );
    if (!ok || !mounted) return;

    finishPayment(
      context,
      from: _from,
      amount: amount,
      title: 'Payment to',
      counterparty: m.name,
      subtitle: 'Payment via QR',
      icon: m.icon,
      receiptTitle: 'Payment successful',
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.merchant;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Payments'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ServiceHeader(
              icon: m.icon,
              color: m.color,
              title: m.name,
              subtitle: m.deal ?? m.category,
            ),
            const SizedBox(height: 20),
            AccountPicker(
              selected: _fromIndex,
              onChanged: (i) => setState(() => _fromIndex = i),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _amountController,
              autofocus: true,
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
