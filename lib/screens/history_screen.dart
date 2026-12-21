import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import 'transaction_detail_screen.dart';

enum _Filter { all, moneyIn, moneyOut }

/// Full transaction history: search, In/Out filter, grouped by month.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _search = TextEditingController();
  String _query = '';
  _Filter _filter = _Filter.all;
  String? _currency; // null = all currencies

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Transaction> _visible(BuildContext context) {
    final q = _query.toLowerCase();
    final list = recentTransactions.where((t) {
      if (_filter == _Filter.moneyIn && t.amount < 0) return false;
      if (_filter == _Filter.moneyOut && t.amount >= 0) return false;
      if (_currency != null && t.currency != _currency) return false;
      if (q.isEmpty) return true;
      // Search in English and in the shown (maybe Khmer) title.
      final text = [
        t.title,
        t.counterparty ?? '',
        t.subtitle,
        transactionTitle(context, t),
        t.referenceNumber,
        t.amount.abs().toStringAsFixed(2),
      ].join(' ').toLowerCase();
      return text.contains(q);
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final items = _visible(context);

    // Totals for the summary row (USD only, to keep it simple).
    double moneyIn = 0, moneyOut = 0;
    for (final t in items.where((t) => t.currency == 'USD')) {
      if (t.amount >= 0) {
        moneyIn += t.amount;
      } else {
        moneyOut -= t.amount;
      }
    }

    // Build the list with a month header before each new month.
    final rows = <Widget>[];
    String? lastMonth;
    for (final t in items) {
      final month = '${monthName(context, t.date.month)} ${t.date.year}';
      if (month != lastMonth) {
        lastMonth = month;
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Text(
            month,
            style: TextStyle(
              color: palette.subtext,
              fontWeight: FontWeight.w600,
            ),
          ),
        ));
      }
      rows.add(_HistoryTile(transaction: t, palette: palette));
    }

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        title: Text(context.tr('Transaction history')),
        actions: [
          PopupMenuButton<String?>(
            icon: const Icon(Icons.currency_exchange),
            tooltip: context.tr('Currency'),
            onSelected: (v) => setState(() => _currency = v == 'all' ? null : v),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'all', child: Text(context.tr('All currencies'))),
              const PopupMenuItem(value: 'USD', child: Text('USD')),
              const PopupMenuItem(value: 'KHR', child: Text('KHR')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: context.tr('Search name, amount or reference'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _search.clear();
                          _query = '';
                        }),
                      ),
                filled: true,
                fillColor: palette.tile,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final (f, label) in [
                  (_Filter.all, 'All'),
                  (_Filter.moneyIn, 'Money in'),
                  (_Filter.moneyOut, 'Money out'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(context.tr(label)),
                      selected: _filter == f,
                      selectedColor: AppColors.teal.withValues(alpha: 0.3),
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
                if (_currency != null)
                  InputChip(
                    label: Text(_currency!),
                    onDeleted: () => setState(() => _currency = null),
                  ),
              ],
            ),
          ),
          // In / out summary
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.tile,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Total(
                    label: context.tr('Money in'),
                    value: '+${formatMoney(moneyIn, 'USD')}',
                    color: AppColors.green,
                    palette: palette,
                  ),
                ),
                Container(width: 1, height: 36, color: palette.divider),
                Expanded(
                  child: _Total(
                    label: context.tr('Money out'),
                    value: '-${formatMoney(moneyOut, 'USD')}',
                    color: AppColors.red,
                    palette: palette,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 56, color: palette.subtext),
                        const SizedBox(height: 8),
                        Text(
                          context.tr('No transactions found'),
                          style: TextStyle(color: palette.subtext),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: rows,
                  ),
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.value,
    required this.color,
    required this.palette,
  });

  final String label;
  final String value;
  final Color color;
  final AbaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: palette.subtext)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.transaction, required this.palette});

  final Transaction transaction;
  final AbaPalette palette;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final income = t.amount >= 0;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: CircleAvatar(
        backgroundColor:
            (income ? AppColors.green : AppColors.teal).withValues(alpha: 0.15),
        child: Icon(t.icon, color: income ? AppColors.green : AppColors.teal),
      ),
      title: Text(
        transactionTitle(context, t),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: palette.text, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${formatDayHeader(t.date)} • ${formatTime(t.date)}',
        style: TextStyle(color: palette.subtext),
      ),
      trailing: Text(
        '${income ? '+' : '-'}${formatMoney(t.amount.abs(), t.currency)}',
        style: TextStyle(
          color: income ? AppColors.green : palette.text,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TransactionDetailScreen(transaction: t),
        ),
      ),
    );
  }
}
