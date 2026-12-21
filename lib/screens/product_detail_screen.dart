import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../data/extras_data.dart';
import '../data/storage.dart';
import '../l10n/strings.dart';
import 'basket_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final BankProduct product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  BankProduct get product => widget.product;
  bool get _inBasket => productBasket.contains(product);

  void _toggleBasket() {
    HapticFeedback.selectionClick();
    setState(() {
      _inBasket ? productBasket.remove(product) : productBasket.add(product);
    });
    AppStorage.saveAll();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(context.tr(
            _inBasket ? 'Added to your basket' : 'Removed from your basket')),
        duration: const Duration(seconds: 1),
      ));
  }

  void _apply() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: Text(context.tr('Application sent')),
        content: Text(
          context.tr(
            'Thank you! We received your application for {x}. '
            'Our team will contact you within 2 working days.',
            {'x': context.tr(product.name)},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.tr('OK')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(product.category)),
        actions: [BasketButton(onChanged: () => setState(() {}))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Center(
            child: Hero(
              tag: 'product-icon-${product.id}',
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: product.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(product.icon, color: product.color, size: 60),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.tr(product.name),
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              label: Text(context.tr(product.highlight)),
              labelStyle: TextStyle(
                color: product.color,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(color: product.color),
            ),
          ),
          const SizedBox(height: 20),

          // Description
          Text(context.tr('About'), style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(context.tr(product.description), style: textTheme.bodyLarge),
          const SizedBox(height: 24),

          // Features
          Text(context.tr('Features'), style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final feature in product.features)
                  ListTile(
                    leading: Icon(Icons.check_circle, color: product.color),
                    title: Text(context.tr(feature)),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Add / remove from the basket (the "Cart").
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  onPressed: _toggleBasket,
                  icon: Icon(_inBasket
                      ? Icons.shopping_basket
                      : Icons.add_shopping_cart),
                  label: Text(context.tr(_inBasket ? 'In basket' : 'Add to basket')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  onPressed: _apply,
                  child: Text(context.tr('Apply now')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
