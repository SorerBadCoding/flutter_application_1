import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/extras_data.dart';
import '../data/storage.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/celebration.dart';

/// The "Cart" (optional assignment feature): products you saved to
/// apply for together, like a shopping basket.
class BasketScreen extends StatefulWidget {
  const BasketScreen({super.key});

  @override
  State<BasketScreen> createState() => _BasketScreenState();
}

class _BasketScreenState extends State<BasketScreen> {
  bool _applied = false;

  Future<void> _applyAll() async {
    final count = productBasket.length;
    HapticFeedback.heavyImpact();
    setState(() {
      productBasket.clear();
      _applied = true;
    });
    AppStorage.saveAll();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Center(child: AnimatedCheck(size: 72)),
        title: Text(context.tr('Applications sent')),
        content: Text(context.tr(
            'We received {n} applications. Our team will contact you within 2 working days.',
            {'n': '$count'})),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.tr('OK')),
          ),
        ],
      ),
    );
    if (mounted) setState(() => _applied = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: Text(context.tr('My basket'))),
          body: productBasket.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shopping_basket_outlined,
                          size: 72, color: palette.subtext),
                      const SizedBox(height: 12),
                      Text(
                        context.tr('Your basket is empty'),
                        style: TextStyle(color: palette.subtext, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('Add products you like, then apply for all at once.'),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: palette.subtext),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final p in List.of(productBasket))
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: p.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(p.icon, color: p.color),
                          ),
                          title: Text(context.tr(p.name)),
                          subtitle: Text(context.tr(p.highlight)),
                          trailing: IconButton(
                            icon: const Icon(Icons.remove_circle_outline,
                                color: AppColors.red),
                            tooltip: context.tr('Remove'),
                            onPressed: () {
                              setState(() => productBasket.remove(p));
                              AppStorage.saveAll();
                            },
                          ),
                        ),
                      ),
                  ],
                ),
          bottomNavigationBar: productBasket.isEmpty
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                      onPressed: _applyAll,
                      child: Text(context.tr('Apply for all ({n})',
                          {'n': '${productBasket.length}'})),
                    ),
                  ),
                ),
        ),
        if (_applied) const Positioned.fill(child: ConfettiBurst()),
      ],
    );
  }
}

/// Basket icon with a red number badge, for app bars.
class BasketButton extends StatelessWidget {
  const BasketButton({super.key, required this.onChanged});

  /// Called after coming back from the basket (items may have changed).
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.tr('My basket'),
      onPressed: () async {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const BasketScreen()),
        );
        onChanged();
      },
      icon: Badge(
        isLabelVisible: productBasket.isNotEmpty,
        label: Text('${productBasket.length}'),
        backgroundColor: AppColors.red,
        child: const Icon(Icons.shopping_basket_outlined),
      ),
    );
  }
}
