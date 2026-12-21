import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../data/storage.dart';
import '../l10n/strings.dart';
import '../services/notifier.dart';
import '../theme.dart';

/// Split a bill (e.g. dinner) with friends: it works out each share
/// and sends payment requests. In this demo, friends "pay back" after
/// a few seconds and you get a real phone notification.
class SplitBillScreen extends StatefulWidget {
  const SplitBillScreen({super.key});

  @override
  State<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends State<SplitBillScreen> {
  final _total = TextEditingController();
  final _note = TextEditingController();
  final Set<String> _friends = {};
  bool _includeMe = true;
  bool _sending = false;

  @override
  void dispose() {
    _total.dispose();
    _note.dispose();
    super.dispose();
  }

  double get _totalValue => double.tryParse(_total.text.trim()) ?? 0;
  int get _people => _friends.length + (_includeMe ? 1 : 0);
  double get _share => _people == 0 ? 0 : _totalValue / _people;

  Future<void> _send() async {
    if (_totalValue <= 0 || _friends.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.tr('Enter the total and pick at least one friend')),
      ));
      return;
    }
    setState(() => _sending = true);
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final share = _share;
    final friends = _friends.toList();
    final note = _note.text.trim().isEmpty ? context.tr('Bill') : _note.text.trim();
    final received = context.tr('Money received');
    final fromText = context.tr('from');
    Notifier.show(
      context.tr('Requests sent'),
      context.tr('Asked {n} friends for {amount} each ({note})', {
        'n': '${friends.length}',
        'amount': formatMoney(share, 'USD'),
        'note': note,
      }),
    );

    // Pretend each friend pays back a few seconds later.
    final usd = accounts.firstWhere((a) => a.currency == 'USD',
        orElse: () => accounts.first);
    for (var i = 0; i < friends.length; i++) {
      Future.delayed(Duration(seconds: 4 + i * 3), () {
        usd.balance += share;
        recentTransactions.insert(
          0,
          Transaction(
            title: 'Received from',
            counterparty: friends[i],
            subtitle: note,
            amount: share,
            currency: 'USD',
            date: DateTime.now(),
            icon: Icons.swap_horiz,
          ),
        );
        AppStorage.saveAll();
        Notifier.show(
          received,
          '+${formatMoney(share, 'USD')} $fromText ${friends[i]} • $note',
        );
      });
    }

    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.call_split, color: AppColors.teal, size: 48),
        title: Text(context.tr('Requests sent')),
        content: Text(context.tr(
            'Each friend pays {amount}. You will get a notification when they pay.',
            {'amount': formatMoney(share, 'USD')})),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.tr('OK')),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        title: Text(context.tr('Split bill')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _total,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              labelText: context.tr('Total bill'),
              prefixText: '\$ ',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: InputDecoration(
              labelText: context.tr('What for? (e.g. Dinner)'),
              prefixIcon: const Icon(Icons.edit_note),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            context.tr('Split with'),
            style: TextStyle(
              color: palette.text,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                avatar: const CircleAvatar(
                  backgroundImage: AssetImage('assets/images/profile.png'),
                ),
                label: Text(context.tr('Me')),
                selected: _includeMe,
                onSelected: (v) => setState(() => _includeMe = v),
              ),
              for (final c in frequentContacts)
                FilterChip(
                  avatar: CircleAvatar(
                    backgroundColor: AppColors.tealDark,
                    child: Text(c.initials,
                        style: const TextStyle(fontSize: 10, color: Colors.white)),
                  ),
                  label: Text(c.name),
                  selected: _friends.contains(c.name),
                  onSelected: (v) => setState(
                      () => v ? _friends.add(c.name) : _friends.remove(c.name)),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // Result card
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.tile,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _share > 0 ? AppColors.teal : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Text(
                  context.tr('Each person pays'),
                  style: TextStyle(color: palette.subtext),
                ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: _share),
                  duration: const Duration(milliseconds: 400),
                  builder: (context, v, _) => Text(
                    formatMoney(v, 'USD'),
                    style: const TextStyle(
                      color: AppColors.teal,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('{n} people', {'n': '$_people'}),
                  style: TextStyle(color: palette.subtext),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _sending ? null : _send,
            icon: const Icon(Icons.send),
            label: Text(context.tr('Send requests')),
          ),
        ),
      ),
    );
  }
}
