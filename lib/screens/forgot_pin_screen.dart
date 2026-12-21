import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/storage.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/payment_flow.dart';

/// Reset the PIN in 3 steps: phone → SMS code → new PIN.
/// The SMS is simulated: the code is shown in a message.
class ForgotPinScreen extends StatefulWidget {
  const ForgotPinScreen({super.key});

  @override
  State<ForgotPinScreen> createState() => _ForgotPinScreenState();
}

class _ForgotPinScreenState extends State<ForgotPinScreen> {
  static const _demoCode = '246810';

  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _pin = TextEditingController();
  final _pin2 = TextEditingController();
  int _step = 0;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _pin.dispose();
    _pin2.dispose();
    super.dispose();
  }

  void _next() {
    setState(() => _error = null);
    switch (_step) {
      case 0:
        if (_phone.text.trim().length < 8) {
          setState(() => _error = context.tr('Enter a valid phone number'));
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(context.tr(
              'Demo SMS: your code is {code}', {'code': _demoCode})),
        ));
        setState(() => _step = 1);
      case 1:
        if (_code.text.trim() != _demoCode) {
          setState(() => _error = context.tr('Wrong code'));
          return;
        }
        setState(() => _step = 2);
      case 2:
        if (_pin.text.length != 4) {
          setState(() => _error = context.tr('PIN must be 4 digits'));
          return;
        }
        if (_pin.text != _pin2.text) {
          setState(() => _error = context.tr('PINs do not match'));
          return;
        }
        userPin = _pin.text;
        AppStorage.saveAll();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.tr('PIN reset. You can log in now.')),
        ));
        Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    const titles = ['Your phone number', 'Enter the SMS code', 'Create a new PIN'];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Forgot PIN?'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ServiceHeader(
            icon: Icons.lock_reset,
            color: AppColors.teal,
            title: 'Reset your PIN',
          ),
          const SizedBox(height: 20),
          // Step indicator
          Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i <= _step ? AppColors.teal : palette.divider,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            context.tr(titles[_step]),
            style: TextStyle(
              color: palette.text,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (_step == 0)
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: context.tr('Phone number'),
                prefixIcon: const Icon(Icons.phone_outlined),
                errorText: _error,
              ),
            ),
          if (_step == 1)
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: context.tr('6-digit code'),
                prefixIcon: const Icon(Icons.sms_outlined),
                counterText: '',
                errorText: _error,
              ),
            ),
          if (_step == 2) ...[
            TextField(
              controller: _pin,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.tr('New PIN'),
                prefixIcon: const Icon(Icons.lock_outline),
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pin2,
              obscureText: true,
              maxLength: 4,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.tr('Confirm new PIN'),
                prefixIcon: const Icon(Icons.lock_outline),
                counterText: '',
                errorText: _error,
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _next,
            child: Text(context.tr(_step == 2 ? 'Save' : 'Continue')),
          ),
        ],
      ),
    );
  }
}
