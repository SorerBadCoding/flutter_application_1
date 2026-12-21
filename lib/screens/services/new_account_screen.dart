import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../l10n/strings.dart';
import '../../widgets/payment_flow.dart';

/// Open a new USD or KHR account. It appears in Accounts right away.
class NewAccountScreen extends StatefulWidget {
  const NewAccountScreen({super.key});

  @override
  State<NewAccountScreen> createState() => _NewAccountScreenState();
}

class _NewAccountScreenState extends State<NewAccountScreen> {
  final _nameController = TextEditingController(text: 'Savings Account');
  String _currency = 'USD';

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final random = Random();
    String block() => random.nextInt(1000).toString().padLeft(3, '0');
    final account = Account(
      name: _nameController.text.trim().isEmpty
          ? 'Savings Account'
          : _nameController.text.trim(),
      number: '000 ${block()} ${block()}',
      balance: 0,
      currency: _currency,
    );
    accounts.add(account);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: Text(context.tr('Account opened')),
        content: Text(
          '${context.tr(account.name)}\n${account.number} • ${account.currency}',
          textAlign: TextAlign.center,
        ),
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
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('New account'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ServiceHeader(
            icon: Icons.edit_note,
            color: Color(0xFF4FB8D6),
            title: 'Open a new account',
            subtitle: 'Free, instant, no paperwork',
          ),
          const SizedBox(height: 24),
          Text(context.tr('Currency')),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'USD', label: Text('USD \$')),
              ButtonSegment(value: 'KHR', label: Text('KHR ៛')),
            ],
            selected: {_currency},
            onSelectionChanged: (s) => setState(() => _currency = s.first),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: context.tr('Account name'),
              prefixIcon: const Icon(Icons.label_outline),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _create,
            child: Text(context.tr('Open account')),
          ),
        ],
      ),
    );
  }
}
