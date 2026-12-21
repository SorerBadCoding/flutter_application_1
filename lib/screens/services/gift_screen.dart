import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/payment_flow.dart';

/// Send money as a gift card with a message.
class GiftScreen extends StatefulWidget {
  const GiftScreen({super.key});

  @override
  State<GiftScreen> createState() => _GiftScreenState();
}

class _GiftScreenState extends State<GiftScreen> {
  static const _designs = [
    ('Happy Birthday', '🎂', [Color(0xFFFF8A65), Color(0xFFD81B60)]),
    ('Thank you', '🙏', [Color(0xFF4FB8D6), Color(0xFF1B4D63)]),
    ('Congratulations', '🎉', [Color(0xFFFFD54F), Color(0xFFF57C00)]),
    ('Happy New Year', '🧧', [Color(0xFFE53935), Color(0xFF7F0000)]),
  ];

  final _formKey = GlobalKey<FormState>();
  final _toController = TextEditingController();
  final _amountController = TextEditingController();
  final _messageController = TextEditingController();
  int _design = 0;
  int _fromIndex = 0;

  Account get _from => accounts[_fromIndex];

  @override
  void dispose() {
    _toController.dispose();
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final amount = double.parse(_amountController.text.trim());
    final to = _toController.text.trim();
    final (name, emoji, _) = _designs[_design];
    final message = _messageController.text.trim();

    final ok = await confirmWithPin(
      context,
      title: 'Send gift',
      amount: amount,
      currency: _from.currency,
      rows: [
        ('To', to),
        ('Card', '$emoji ${context.tr(name)}'),
      ],
    );
    if (!ok || !mounted) return;

    finishPayment(
      context,
      from: _from,
      amount: amount,
      title: 'Gift to',
      counterparty: to,
      subtitle: message.isEmpty ? name : message,
      icon: Icons.card_giftcard,
      receiptTitle: 'Gift sent',
      extraRows: [('Card', '$emoji ${context.tr(name)}')],
    );
  }

  @override
  Widget build(BuildContext context) {
    final (name, emoji, colors) = _designs[_design];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Gifts'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Preview of the gift card
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 170,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(colors: colors),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          context.tr(name),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _amountController.text.isEmpty
                              ? ''
                              : formatMoney(
                                  double.tryParse(_amountController.text) ?? 0,
                                  _from.currency),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(emoji, style: const TextStyle(fontSize: 64)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _designs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) => ChoiceChip(
                  label: Text('${_designs[i].$2} ${context.tr(_designs[i].$1)}'),
                  selected: i == _design,
                  onSelected: (_) => setState(() => _design = i),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                for (final c in frequentContacts)
                  ActionChip(
                    label: Text(c.name),
                    onPressed: () => setState(() => _toController.text = c.name),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _toController,
              decoration: InputDecoration(
                labelText: context.tr('Account number or name'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.tr('Enter who to send to')
                  : null,
            ),
            const SizedBox(height: 12),
            AccountPicker(
              selected: _fromIndex,
              onChanged: (i) => setState(() => _fromIndex = i),
            ),
            TextFormField(
              controller: _amountController,
              onChanged: (_) => setState(() {}),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: context.tr('Amount'),
                prefixText: _from.currency == 'KHR' ? '៛ ' : '\$ ',
              ),
              validator: (v) => validateAmount(context, v, _from),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageController,
              maxLength: 60,
              decoration: InputDecoration(
                labelText: context.tr('Message (optional)'),
                prefixIcon: const Icon(Icons.chat_bubble_outline),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _send,
              icon: const Icon(Icons.card_giftcard),
              label: Text(context.tr('Send gift')),
              style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            ),
          ],
        ),
      ),
    );
  }
}
