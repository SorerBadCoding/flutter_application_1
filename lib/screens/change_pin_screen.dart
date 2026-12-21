import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/storage.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/payment_flow.dart';

/// Change the 4-digit PIN (used for login and to confirm payments).
class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPin = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _newPin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Widget _pinField(TextEditingController c, String label,
      String? Function(String?) validator) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        obscureText: true,
        maxLength: 4,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: context.tr(label),
          counterText: '',
          prefixIcon: const Icon(Icons.lock_outline),
        ),
        validator: validator,
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    userPin = _newPin.text;
    AppStorage.saveAll();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('PIN changed'))),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    String? fourDigits(String? v) =>
        (v == null || v.length != 4) ? context.tr('PIN must be 4 digits') : null;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Change PIN'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const ServiceHeader(
              icon: Icons.password,
              color: AppColors.teal,
              title: 'Change PIN',
              subtitle: 'Use a PIN that is hard to guess',
            ),
            const SizedBox(height: 24),
            _pinField(_current, 'Current PIN', (v) {
              if (fourDigits(v) != null) return fourDigits(v);
              if (userPin.isNotEmpty && v != userPin) {
                return context.tr('Wrong PIN');
              }
              return null;
            }),
            _pinField(_newPin, 'New PIN', (v) {
              if (fourDigits(v) != null) return fourDigits(v);
              if (v == _current.text) {
                return context.tr('New PIN must be different');
              }
              if (v == '1234' || v == '0000' || v == '1111') {
                return context.tr('This PIN is too easy to guess');
              }
              return null;
            }),
            _pinField(_confirm, 'Confirm new PIN', (v) {
              if (v != _newPin.text) return context.tr('PINs do not match');
              return null;
            }),
            const SizedBox(height: 10),
            FilledButton(onPressed: _save, child: Text(context.tr('Save'))),
          ],
        ),
      ),
    );
  }
}
