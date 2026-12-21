import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../services/notifier.dart';
import '../theme.dart';
import 'aba_widgets.dart';
import 'celebration.dart';

/// Shared pieces used by every "pay money" screen:
///  * AccountPicker   – choose which account to pay from
///  * confirmWithPin  – bottom sheet that asks for the PIN
///  * finishPayment   – takes the money and shows the receipt

/// List of accounts to choose from.
class AccountPicker extends StatelessWidget {
  const AccountPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < accounts.length; i++)
          AccountOption(
            account: accounts[i],
            selected: i == selected,
            onTap: () => onChanged(i),
          ),
      ],
    );
  }
}

class AccountOption extends StatelessWidget {
  const AccountOption({
    super.key,
    required this.account,
    required this.selected,
    required this.onTap,
  });

  final Account account;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.teal : palette.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            const TealIcon(Icons.account_balance_wallet, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(account.name),
                    style: TextStyle(
                      color: palette.text,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(account.number, style: TextStyle(color: palette.subtext)),
                ],
              ),
            ),
            Text(
              formatMoney(account.balance, account.currency),
              style: TextStyle(color: palette.text, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? AppColors.teal : palette.subtext,
            ),
          ],
        ),
      ),
    );
  }
}

/// Validates an amount typed by the user. Returns an error or null.
String? validateAmount(BuildContext context, String? text, Account from) {
  final amount = double.tryParse(text?.trim() ?? '');
  if (amount == null || amount <= 0) return context.tr('Enter an amount');
  if (amount > from.balance) {
    return context.tr('Not enough money in this account');
  }
  return null;
}

/// Shows the summary + PIN sheet. Returns true if the PIN was right.
/// [rows] are (English label, value) pairs.
Future<bool> confirmWithPin(
  BuildContext context, {
  required double amount,
  required String currency,
  required List<(String, String)> rows,
  String title = 'Confirm transfer',
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AbaPalette.of(context).background,
    builder: (_) => _PinSheet(
      title: title,
      amount: amount,
      currency: currency,
      rows: rows,
    ),
  );
  return result == true;
}

class _PinSheet extends StatefulWidget {
  const _PinSheet({
    required this.title,
    required this.amount,
    required this.currency,
    required this.rows,
  });

  final String title;
  final double amount;
  final String currency;
  final List<(String, String)> rows;

  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  final _pinController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _confirm() {
    final pin = _pinController.text;
    if (pin.length != 4) {
      setState(() => _error = context.tr('PIN must be 4 digits'));
    } else if (userPin.isNotEmpty && pin != userPin) {
      setState(() => _error = context.tr('Wrong PIN'));
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Padding(
      // Moves the sheet up above the keyboard.
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(widget.title),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.text,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            formatMoney(widget.amount, widget.currency),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.teal,
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          for (final (label, value) in widget.rows)
            InfoRow(label: context.tr(label), value: value),
          InfoRow(
            label: context.tr('Fee'),
            value: context.tr('Free'),
            valueColor: AppColors.green,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pinController,
            autofocus: true,
            obscureText: true,
            maxLength: 4,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, letterSpacing: 16),
            onSubmitted: (_) => _confirm(),
            decoration: InputDecoration(
              labelText: context.tr('Enter your PIN'),
              counterText: '',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _confirm,
            child: Text(context.tr('Confirm')),
          ),
        ],
      ),
    );
  }
}

/// Takes the money from [from], saves it in the history and opens
/// the receipt (replacing the current screen).
/// [extraRows] are (English label, value) pairs shown on the receipt.
void finishPayment(
  BuildContext context, {
  required Account from,
  required double amount,
  required String title,
  String? counterparty,
  required String subtitle,
  required IconData icon,
  String receiptTitle = 'Transfer successful',
  List<(String, String)> extraRows = const [],
}) {
  from.balance -= amount;
  final transaction = Transaction(
    title: title,
    counterparty: counterparty,
    subtitle: subtitle,
    amount: -amount,
    currency: from.currency,
    date: DateTime.now(),
    icon: icon,
  );
  recentTransactions.insert(0, transaction);
  // Real phone notification, like a bank's SMS / push alert.
  Notifier.show(
    context.tr('Money sent'),
    '-${formatMoney(amount, from.currency)} • ${transactionTitle(context, transaction)}',
  );

  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => ReceiptScreen(
        transaction: transaction,
        from: from,
        title: receiptTitle,
        extraRows: extraRows,
      ),
    ),
  );
}

/// Receipt with a big green tick.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({
    super.key,
    required this.transaction,
    required this.from,
    this.title = 'Transfer successful',
    this.extraRows = const [],
  });

  final Transaction transaction;
  final Account from;
  final String title;
  final List<(String, String)> extraRows;

  /// Copies the receipt as text so it can be pasted into Telegram etc.
  void _copyReceipt(BuildContext context) {
    final t = transaction;
    final text = StringBuffer()
      ..writeln('ABA Clone - ${context.tr(title)}')
      ..writeln('${context.tr('Amount')}: -${formatMoney(t.amount, t.currency)}')
      ..writeln('${context.tr('To')}: ${transactionTitle(context, t)}')
      ..writeln('${context.tr('Reference')}: ${t.referenceNumber}')
      ..writeln('${context.tr('Date')}: ${formatDate(t.date)}');
    for (final (label, value) in extraRows) {
      text.writeln('${context.tr(label)}: $value');
    }
    Clipboard.setData(ClipboardData(text: text.toString()));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(context.tr(
            'Receipt copied. Paste it in Telegram or Messenger to share.')),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final t = transaction;

    // Confetti falls over the receipt (it ignores taps).
    return Stack(
      children: [
        _receipt(context, palette, t),
        const Positioned.fill(child: ConfettiBurst()),
      ],
    );
  }

  Widget _receipt(BuildContext context, AbaPalette palette, Transaction t) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const SizedBox(height: 24),
                    // The tick pops in and draws itself.
                    const Center(child: AnimatedCheck(size: 96)),
                    const SizedBox(height: 20),
                    Text(
                      context.tr(title),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '-${formatMoney(t.amount, t.currency)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.red,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 8),
                        child: Column(
                          children: [
                            InfoRow(
                              label: context.tr('To'),
                              value: t.counterparty ?? context.tr(t.title),
                            ),
                            InfoRow(
                              label: context.tr('From'),
                              value:
                                  '${context.tr(from.name)} • ${from.number}',
                            ),
                            for (final (label, value) in extraRows)
                              InfoRow(label: context.tr(label), value: value),
                            InfoRow(
                              label: context.tr('Reference'),
                              value: t.referenceNumber,
                            ),
                            InfoRow(
                              label: context.tr('Date'),
                              value: formatDate(t.date),
                            ),
                            InfoRow(
                              label: context.tr('Note'),
                              value: context.tr(t.subtitle),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copyReceipt(context),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(context.tr('Share')),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(context.tr('Done')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row of quick amount buttons ($1, $5, ...).
class QuickAmounts extends StatelessWidget {
  const QuickAmounts({
    super.key,
    required this.amounts,
    required this.currency,
    required this.onPick,
  });

  final List<double> amounts;
  final String currency;
  final ValueChanged<double> onPick;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final a in amounts)
          ActionChip(
            label: Text(formatMoney(a, currency)),
            onPressed: () => onPick(a),
          ),
      ],
    );
  }
}

/// Simple screen header used by service pages: big icon + title + text.
class ServiceHeader extends StatelessWidget {
  const ServiceHeader({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Column(
      children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: color.withValues(alpha: 0.18),
          child: Icon(icon, color: color, size: 34),
        ),
        const SizedBox(height: 12),
        Text(
          context.tr(title),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.text,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            context.tr(subtitle!),
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.subtext, fontSize: 15),
          ),
        ],
      ],
    );
  }
}
