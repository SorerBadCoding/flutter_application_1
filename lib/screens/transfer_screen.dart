import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/payment_flow.dart';

/// Opens the transfer screen. [to] and [amount] are filled in if given.
Future<void> openTransfer(
  BuildContext context, {
  String? to,
  double? amount,
  String? note,
}) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => TransferScreen(
        initialRecipient: to,
        initialAmount: amount,
        initialNote: note,
      ),
    ),
  );
}

/// Choose account, recipient, amount and note → PIN → receipt.
class TransferScreen extends StatefulWidget {
  const TransferScreen({
    super.key,
    this.initialRecipient,
    this.initialAmount,
    this.initialNote,
  });

  final String? initialRecipient;
  final double? initialAmount;
  final String? initialNote;

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _toController =
      TextEditingController(text: widget.initialRecipient ?? '');
  late final _amountController = TextEditingController(
    text: widget.initialAmount == null
        ? ''
        : widget.initialAmount!.toStringAsFixed(2),
  );
  late final _noteController =
      TextEditingController(text: widget.initialNote ?? '');
  int _fromIndex = 0;

  Account get _from => accounts[_fromIndex];

  @override
  void dispose() {
    _toController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final amount = double.parse(_amountController.text.trim());
    final to = _toController.text.trim();
    final note = _noteController.text.trim();

    final ok = await confirmWithPin(
      context,
      amount: amount,
      currency: _from.currency,
      rows: [
        ('To', to),
        ('From', '${context.tr(_from.name)} • ${_from.number}'),
      ],
    );
    if (!ok || !mounted) return;

    finishPayment(
      context,
      from: _from,
      amount: amount,
      title: 'Transfer to',
      counterparty: to,
      subtitle: note.isEmpty ? 'Bank transfer' : note,
      icon: Icons.swap_horiz,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final labelStyle = TextStyle(
      color: palette.text,
      fontSize: 17,
      fontWeight: FontWeight.w600,
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Transfer'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(context.tr('From'), style: labelStyle),
            const SizedBox(height: 10),
            AccountPicker(
              selected: _fromIndex,
              onChanged: (i) => setState(() => _fromIndex = i),
            ),
            const SizedBox(height: 16),

            Text(context.tr('To'), style: labelStyle),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final contact in frequentContacts)
                  ChoiceChip(
                    avatar: CircleAvatar(
                      backgroundColor: AppColors.tealDark,
                      child: Text(
                        contact.initials,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                    label: Text(contact.name),
                    selected: _toController.text == contact.name,
                    onSelected: (_) =>
                        setState(() => _toController.text = contact.name),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _toController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: context.tr('Account number or name'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? context.tr('Enter who to send to')
                  : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: context.tr('Amount'),
                prefixText: _from.currency == 'KHR' ? '៛ ' : '\$ ',
                helperText: formatMoney(_from.balance, _from.currency),
              ),
              validator: (value) => validateAmount(context, value, _from),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _noteController,
              maxLength: 50,
              decoration: InputDecoration(
                labelText: context.tr('Note (optional)'),
                prefixIcon: const Icon(Icons.edit_note),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _continue,
              child: Text(context.tr('Continue')),
            ),
          ],
        ),
      ),
    );
  }
}
