import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/more_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import 'history_screen.dart';
import 'services/cards_screen.dart';
import 'services/exchange_screen.dart';
import 'transfer_screen.dart';

/// One chat bubble. [action] adds a button under Navi's answer.
class _Message {
  _Message(this.text, {required this.fromUser, this.action});

  final String text;
  final bool fromUser;
  final ({String label, void Function(BuildContext) open})? action;
}

/// "Ask Navi": a small assistant that answers banking questions.
/// The answers are simple rules (keywords), no internet needed.
class NaviChatScreen extends StatefulWidget {
  const NaviChatScreen({super.key});

  @override
  State<NaviChatScreen> createState() => _NaviChatScreenState();
}

class _NaviChatScreenState extends State<NaviChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [];
  bool _typing = false;

  static const _suggestions = [
    'What is my balance?',
    'How do I transfer money?',
    'Exchange rate today',
    'Lock my card',
    'Show my spending',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messages.isEmpty) {
      _messages.add(_Message(
        context.tr('Hi {name}! I am Navi. How can I help you today?',
            {'name': currentUser.name.split(' ').first}),
        fromUser: false,
      ));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    text = text.trim();
    if (text.isEmpty || _typing) return;
    _input.clear();
    setState(() {
      _messages.add(_Message(text, fromUser: true));
      _typing = true;
    });
    _scrollDown();

    // Pretend Navi is thinking.
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    setState(() {
      _typing = false;
      _messages.add(_answer(text.toLowerCase()));
    });
    _scrollDown();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  bool _has(String q, List<String> words) => words.any(q.contains);

  _Message _answer(String q) {
    String t(String s, [Map<String, String>? args]) => context.tr(s, args ?? const {});

    if (_has(q, ['balance', 'money do i have', 'សមតុល្យ', 'លុយ'])) {
      final lines = [
        for (final a in accounts)
          '• ${t(a.name)}: ${formatMoney(a.balance, a.currency)}',
      ].join('\n');
      return _Message('${t('Here are your balances:')}\n$lines', fromUser: false);
    }
    if (_has(q, ['transfer', 'send', 'ផ្ទេរ', 'ផ្ញើ'])) {
      return _Message(
        t('Tap Transfers on the home screen, choose who to send to, type the amount, then confirm with your PIN. Want to start now?'),
        fromUser: false,
        action: (label: t('Open Transfers'), open: (c) => openTransfer(c)),
      );
    }
    if (_has(q, ['exchange', 'rate', 'dollar', 'riel', 'អត្រា', 'ប្តូរ'])) {
      final usd = exchangeRates['USD']!;
      return _Message(
        t('Today 1 USD = {buy} KHR (we buy) and {sell} KHR (we sell).', {
          'buy': usd.$1.toStringAsFixed(0),
          'sell': usd.$2.toStringAsFixed(0),
        }),
        fromUser: false,
        action: (label: t('Open Exchange'), open: (c) => _go(c, const ExchangeScreen())),
      );
    }
    if (_has(q, ['card', 'lock', 'lost', 'កាត', 'ចាក់សោ'])) {
      return _Message(
        t('You can lock or unlock your card any time in Cards. If it was stolen, lock it first, then call us.'),
        fromUser: false,
        action: (label: t('Open Cards'), open: (c) => _go(c, const CardsScreen())),
      );
    }
    if (_has(q, ['spend', 'history', 'transaction', 'ចំណាយ', 'ប្រវត្តិ'])) {
      final out = recentTransactions
          .where((tx) => tx.amount < 0 && tx.currency == 'USD')
          .fold<double>(0, (sum, tx) => sum - tx.amount);
      return _Message(
        t('You spent {amount} in your recent USD transactions.',
            {'amount': formatMoney(out, 'USD')}),
        fromUser: false,
        action: (label: t('View history'), open: (c) => _go(c, const HistoryScreen())),
      );
    }
    if (_has(q, ['pin', 'password', 'លេខកូដ'])) {
      return _Message(
        t('To change your PIN go to Settings > Change PIN. Never share your PIN with anyone, even bank staff.'),
        fromUser: false,
      );
    }
    if (_has(q, ['hello', 'hi', 'hey', 'សួស្តី'])) {
      return _Message(t('Hello! Ask me about your balance, transfers, cards or exchange rates.'),
          fromUser: false);
    }
    if (_has(q, ['thank', 'អរគុណ'])) {
      return _Message(t('You are welcome! 😊'), fromUser: false);
    }
    return _Message(
      t('Sorry, I am still learning. Try one of the questions below.'),
      fromUser: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.navi,
              child: Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Navi'),
                Text(
                  context.tr('Online'),
                  style: const TextStyle(fontSize: 12, color: AppColors.green),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_typing ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _messages.length) return const _TypingBubble();
                return _Bubble(message: _messages[i], palette: palette);
              },
            ),
          ),

          // Suggestion chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _suggestions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => ActionChip(
                label: Text(context.tr(_suggestions[i])),
                onPressed: () => _send(context.tr(_suggestions[i])),
              ),
            ),
          ),

          // Input
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: context.tr('Ask Navi anything...'),
                        filled: true,
                        fillColor: palette.tile,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.navi),
                    onPressed: () => _send(_input.text),
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _go(BuildContext context, Widget screen) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => screen));

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.palette});

  final _Message message;
  final AbaPalette palette;

  @override
  Widget build(BuildContext context) {
    final mine = message.fromUser;
    final action = message.action;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child),
      ),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: mine ? AppColors.tealDark : palette.tile,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(mine ? 18 : 4),
              bottomRight: Radius.circular(mine ? 4 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  color: mine ? Colors.white : palette.text,
                  height: 1.4,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.teal,
                    side: const BorderSide(color: AppColors.teal),
                  ),
                  onPressed: () => action.open(context),
                  child: Text(action.label),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Three bouncing dots while Navi is "typing".
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: palette.tile,
          borderRadius: BorderRadius.circular(18),
        ),
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Transform.translate(
                  offset: Offset(
                    0,
                    -4 * (1 - ((_c.value * 3 - i).abs() % 3).clamp(0, 1)),
                  ),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: palette.subtext,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

