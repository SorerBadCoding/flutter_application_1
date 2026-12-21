import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import 'basket_screen.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _category = 'All';
  String _query = '';

  List<BankProduct> get _filtered {
    return products.where((p) {
      final matchesCategory = _category == 'All' || p.category == _category;
      final q = _query.toLowerCase();
      // Search works in both English and Khmer.
      final matchesSearch = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          context.tr(p.name).toLowerCase().contains(q) ||
          p.shortDescription.toLowerCase().contains(q) ||
          context.tr(p.shortDescription).toLowerCase().contains(q);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Products')),
        actions: [BasketButton(onChanged: () => setState(() {}))],
      ),
      body: Column(
        children: [
          // Search (optional feature from the assignment)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: context.tr('Search products'),
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
            ),
          ),

          // Category filter
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: productCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final category = productCategories[i];
                return ChoiceChip(
                  label: Text(context.tr(category)),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                );
              },
            ),
          ),

          // Product list
          Expanded(
            child: items.isEmpty
                ? Center(child: Text(context.tr('No products found')))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, i) => _ProductCard(
                      product: items[i],
                      onBack: () => setState(() {}),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onBack});

  final BankProduct product;
  final VoidCallback onBack; // refreshes the basket badge

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProductDetailScreen(product: product),
            ),
          );
          onBack();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Hero(
                tag: 'product-icon-${product.id}',
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: product.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(product.icon, color: product.color, size: 30),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(product.name),
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(context.tr(product.shortDescription),
                        style: textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(product.highlight),
                      style: TextStyle(
                        color: product.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
