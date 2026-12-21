import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import 'history_screen.dart';
import 'transaction_detail_screen.dart';

/// Opens the "ABA' Notifications" bottom sheet.
void showNotificationsSheet(BuildContext context, {int initialTab = 0}) {
  final palette = AbaPalette.of(context);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: palette.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: (_) => NotificationsSheet(initialTab: initialTab),
  );
}

class NotificationsSheet extends StatefulWidget {
  const NotificationsSheet({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<NotificationsSheet> {
  static const _tabs = ['Important', 'Transactions', 'Messages'];
  late int _tab = widget.initialTab;

  /// Turns the selected tab's data into one simple list of entries.
  List<_Entry> get _entries {
    if (_tab == 1) {
      return recentTransactions
          .map((t) => _Entry(
                title: transactionTitle(context, t),
                body: '${context.tr(t.amount < 0 ? 'Paid' : 'Received')} '
                    '${formatMoney(t.amount, t.currency)} • '
                    '${context.tr(t.subtitle)}',
                date: t.date,
                icon: t.icon,
                amountColor: t.amount < 0 ? AppColors.red : AppColors.green,
                transaction: t,
              ))
          .toList();
    }
    final category = _tab == 0 ? 'important' : 'messages';
    return bankNotifications
        .where((n) => n.category == category)
        .map((n) => _Entry(
              title: context.tr(n.title),
              body: context.tr(n.body),
              date: n.date,
              icon: n.icon,
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);

    // Build the list, adding a date header whenever the day changes.
    final children = <Widget>[];
    String? lastHeader;
    for (final entry in _entries) {
      final header = formatDayHeader(entry.date);
      if (header != lastHeader) {
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
          child: Text(
            header,
            style: TextStyle(
              color: palette.text,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ));
        lastHeader = header;
      }
      children.add(_NotificationCard(entry: entry));
    }

    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title: ABA' Notifications
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  color: palette.text,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                children: [
                  const TextSpan(
                      text: 'ABA', style: TextStyle(letterSpacing: 3)),
                  const TextSpan(
                      text: "'", style: TextStyle(color: AppColors.red)),
                  TextSpan(text: '  ${context.tr('Notifications')}'),
                ],
              ),
            ),
          ),

          // Segmented tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final selected = i == _tab;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tab = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF64ADD9)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              context.tr(_tabs[i]),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: selected ? Colors.white : palette.subtext,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (i == 1 && !selected)
                            Container(
                              margin: const EdgeInsets.only(left: 4, bottom: 10),
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppColors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          Expanded(
            child: children.isEmpty
                ? Center(
                    child: Text(context.tr('Nothing here yet'),
                        style: TextStyle(color: palette.subtext)),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      ...children,
                      // "See all" opens the full history with search.
                      if (_tab == 1)
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const HistoryScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.history, color: AppColors.teal),
                          label: Text(
                            context.tr('See all transactions'),
                            style: const TextStyle(color: AppColors.teal),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Entry {
  final String title;
  final String body;
  final DateTime date;
  final IconData icon;
  final Color? amountColor;
  final Transaction? transaction; // set for the Transactions tab

  const _Entry({
    required this.title,
    required this.body,
    required this.date,
    required this.icon,
    this.amountColor,
    this.transaction,
  });
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final transaction = entry.transaction;
    return GestureDetector(
      // Transactions open their detail page.
      onTap: transaction == null
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      TransactionDetailScreen(transaction: transaction),
                ),
              ),
      child: _card(palette),
    );
  }

  Widget _card(AbaPalette palette) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFF1F5F8B),
            child: Icon(entry.icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        style: TextStyle(
                          color: entry.amountColor ?? palette.text,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      formatTime(entry.date),
                      style: TextStyle(color: palette.subtext),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  entry.body,
                  style: TextStyle(
                    color: palette.text.withValues(alpha: 0.85),
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
