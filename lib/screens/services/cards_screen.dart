import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/aba_widgets.dart';

/// Swipe between cards; lock/unlock, online payments, daily limit.
class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final _pageController = PageController(viewportFraction: 0.88);
  int _index = 0;
  bool _showNumber = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.tr(text))));
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final card = bankCards[_index];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Cards'))),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          SizedBox(
            height: 210,
            child: PageView.builder(
              controller: _pageController,
              itemCount: bankCards.length,
              onPageChanged: (i) => setState(() {
                _index = i;
                _showNumber = false;
              }),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _CardVisual(
                  card: bankCards[i],
                  showNumber: _showNumber && i == _index,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Page dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < bankCards.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _index ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _index ? AppColors.teal : palette.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: Icon(
                          card.locked ? Icons.lock : Icons.lock_open,
                          color: card.locked ? AppColors.red : null,
                        ),
                        title: Text(context.tr('Lock card')),
                        subtitle: Text(context.tr(
                            'Stops all payments until you unlock it')),
                        value: card.locked,
                        onChanged: (v) {
                          setState(() => card.locked = v);
                          _toast(v ? 'Card locked' : 'Card unlocked');
                        },
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.language),
                        title: Text(context.tr('Online payments')),
                        value: card.onlinePayments,
                        onChanged: card.locked
                            ? null
                            : (v) => setState(() => card.onlinePayments = v),
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.visibility_outlined),
                        title: Text(context.tr('Show card number')),
                        value: _showNumber,
                        onChanged: (v) => setState(() => _showNumber = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              context.tr('Daily limit'),
                              style: TextStyle(
                                color: palette.text,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              formatMoney(card.dailyLimit, 'USD'),
                              style: const TextStyle(
                                color: AppColors.teal,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: card.dailyLimit,
                          min: 100,
                          max: 5000,
                          divisions: 49,
                          label: formatMoney(card.dailyLimit, 'USD'),
                          onChanged: card.locked
                              ? null
                              : (v) => setState(() => card.dailyLimit = v),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    child: Column(
                      children: [
                        InfoRow(
                          label: context.tr('Card'),
                          value: context.tr(card.name),
                        ),
                        InfoRow(label: context.tr('Expiry'), value: card.expiry),
                        InfoRow(
                          label: context.tr('Status'),
                          value: context.tr(card.locked ? 'Locked' : 'Active'),
                          valueColor:
                              card.locked ? AppColors.red : AppColors.green,
                        ),
                      ],
                    ),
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

class _CardVisual extends StatelessWidget {
  const _CardVisual({required this.card, required this.showNumber});

  final BankCard card;
  final bool showNumber;

  @override
  Widget build(BuildContext context) {
    final number = showNumber
        ? '4532 7610 0089 ${card.last4}'
        : '••••  ••••  ••••  ${card.last4}';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: card.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: 'ABA'),
                          TextSpan(
                            text: "'",
                            style: TextStyle(color: AppColors.red),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      card.network,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // Chip
                Container(
                  width: 44,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE8C872), Color(0xFFB8913A)],
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      currentUser.name.toUpperCase(),
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const Spacer(),
                    Text(
                      card.expiry,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (card.locked)
            Container(
              color: Colors.black.withValues(alpha: 0.6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock, color: Colors.white, size: 44),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('Locked'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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
