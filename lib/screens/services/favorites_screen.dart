import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../transfer_screen.dart';
import 'payments_screen.dart';

/// Saved payment templates. Tap "Pay" to pay again, swipe to delete,
/// "+" to add a new one.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  Future<void> _pay(PaymentTemplate t) async {
    final biller = t.isBill ? findBiller(t.recipient) : null;
    if (biller != null) {
      await openPayBill(context, biller, amount: t.amount);
    } else {
      await openTransfer(context, to: t.recipient, amount: t.amount, note: t.name);
    }
  }

  Future<void> _add() async {
    final template = await showModalBottomSheet<PaymentTemplate>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _AddTemplateSheet(),
    );
    if (template != null) setState(() => paymentTemplates.add(template));
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Favorites'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: Text(context.tr('Add')),
      ),
      body: paymentTemplates.isEmpty
          ? Center(
              child: Text(
                context.tr('Nothing here yet'),
                style: TextStyle(color: palette.subtext),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                Text(
                  context.tr('Swipe left to delete'),
                  style: TextStyle(color: palette.subtext),
                ),
                const SizedBox(height: 10),
                for (final t in List.of(paymentTemplates))
                  Dismissible(
                    key: ObjectKey(t),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) {
                      setState(() => paymentTemplates.remove(t));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.tr('Removed'))),
                      );
                    },
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor:
                              AppColors.teal.withValues(alpha: 0.15),
                          child: Icon(t.icon, color: AppColors.teal),
                        ),
                        title: Text(
                          context.tr(t.name),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${context.tr(t.recipient)} • '
                          '${formatMoney(t.amount, 'USD')}',
                        ),
                        trailing: FilledButton.tonal(
                          // The app theme makes buttons full width;
                          // here it must be small to fit in the row.
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(72, 40),
                          ),
                          onPressed: () => _pay(t),
                          child: Text(context.tr('Pay')),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Bottom sheet to create a new transfer template.
class _AddTemplateSheet extends StatefulWidget {
  const _AddTemplateSheet();

  @override
  State<_AddTemplateSheet> createState() => _AddTemplateSheetState();
}

class _AddTemplateSheetState extends State<_AddTemplateSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _recipient = TextEditingController();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _recipient.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('New favorite'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: context.tr('Name')),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.tr('Please fill in this field')
                  : null,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final c in frequentContacts)
                  ActionChip(
                    label: Text(c.name),
                    onPressed: () => _recipient.text = c.name,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _recipient,
              decoration:
                  InputDecoration(labelText: context.tr('Account number or name')),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.tr('Enter who to send to')
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: context.tr('Amount'),
                prefixText: '\$ ',
              ),
              validator: (v) {
                final a = double.tryParse(v?.trim() ?? '');
                return (a == null || a <= 0)
                    ? context.tr('Enter an amount')
                    : null;
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                Navigator.of(context).pop(PaymentTemplate(
                  name: _name.text.trim(),
                  recipient: _recipient.text.trim(),
                  amount: double.parse(_amount.text.trim()),
                  icon: Icons.swap_horiz,
                ));
              },
              child: Text(context.tr('Save')),
            ),
          ],
        ),
      ),
    );
  }
}
