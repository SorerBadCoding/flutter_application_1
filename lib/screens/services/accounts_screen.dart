import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/mock_data.dart';
import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/aba_widgets.dart';
import '../history_screen.dart';
import '../receive_screen.dart';
import '../transaction_detail_screen.dart';
import '../transfer_screen.dart';
import 'new_account_screen.dart';

/// All accounts with the total balance.
class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  bool _show = true;

  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {}); // balances may have changed
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final total = accounts.fold<double>(
      0,
      (sum, a) => sum + convertCurrency(a.balance, a.currency, 'USD'),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Accounts')),
        actions: [
          IconButton(
            tooltip: context.tr('Transaction history'),
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _show = !_show),
            icon: Icon(_show
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Total balance card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [AppColors.tealDark, AppColors.navyDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Total balance'),
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  _show ? '≈ ${formatMoney(total, 'USD')}' : '••••••',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('All accounts in USD'),
                  style: const TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          for (final account in accounts)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: const TealIcon(Icons.account_balance_wallet, size: 36),
                title: Text(
                  context.tr(account.name),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  account.isDefault
                      ? '${account.number} • ${context.tr('Default')}'
                      : account.number,
                ),
                trailing: Text(
                  _show
                      ? formatMoney(account.balance, account.currency)
                      : '••••',
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                onTap: () => _open(AccountDetailScreen(account: account)),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _open(const NewAccountScreen()),
            icon: const Icon(Icons.add),
            label: Text(context.tr('Open a new account')),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One account: balance, number, quick actions and its transactions.
class AccountDetailScreen extends StatefulWidget {
  const AccountDetailScreen({super.key, required this.account});

  final Account account;

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final account = widget.account;
    final history = recentTransactions
        .where((t) => t.currency == account.currency)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr(account.name))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: palette.tile,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatMoney(account.balance, account.currency),
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      account.number,
                      style: TextStyle(
                        color: palette.subtext,
                        fontSize: 16,
                        letterSpacing: 1.5,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.copy, size: 18, color: palette.subtext),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: account.number));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.tr('Copied'))),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          await openTransfer(context);
                          if (mounted) setState(() {});
                        },
                        icon: const Icon(Icons.north_east),
                        label: Text(context.tr('Send')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => openReceive(context),
                        icon: const Icon(Icons.south_west),
                        label: Text(context.tr('Receive')),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SectionTitle('Transactions'),
          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  context.tr('Nothing here yet'),
                  style: TextStyle(color: palette.subtext),
                ),
              ),
            ),
          for (final t in history)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(child: Icon(t.icon, size: 20)),
                title: Text(transactionTitle(context, t)),
                subtitle: Text(formatDate(t.date)),
                trailing: Text(
                  '${t.amount < 0 ? '-' : '+'}'
                  '${formatMoney(t.amount, t.currency)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: t.amount < 0 ? AppColors.red : AppColors.green,
                  ),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TransactionDetailScreen(transaction: t),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
