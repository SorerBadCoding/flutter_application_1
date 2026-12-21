import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../data/mock_data.dart';
import '../data/storage.dart';
import '../l10n/strings.dart';
import '../services/notifier.dart';
import '../theme.dart';
import 'forgot_pin_screen.dart';
import 'login_screen.dart';
import 'main_shell.dart';

enum PinMode {
  /// First time: choose a PIN, then type it again.
  create,

  /// Returning user: type the PIN to open the app.
  unlock,
}

/// ABA-style PIN pad: 4 dots and a big round number keypad.
class PinScreen extends StatefulWidget {
  const PinScreen({super.key, required this.mode});

  final PinMode mode;

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  String? _firstPin; // create mode: the PIN typed the first time
  String? _error;
  bool _busy = false;

  // Shakes the dots left/right when the PIN is wrong.
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void initState() {
    super.initState();
    // Like real bank apps: ask for the fingerprint right away.
    if (widget.mode == PinMode.unlock && AppStorage.fingerprintLogin) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fingerprint());
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  String get _title {
    if (widget.mode == PinMode.unlock) return 'Enter your PIN';
    return _firstPin == null ? 'Create a 4-digit PIN' : 'Enter the PIN again';
  }

  void _press(String digit) {
    if (_busy || _pin.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length == 4) _done();
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _wrong(String message) async {
    HapticFeedback.heavyImpact();
    setState(() => _error = message);
    await _shake.forward(from: 0);
    if (mounted) setState(() => _pin = '');
  }

  Future<void> _done() async {
    if (widget.mode == PinMode.create) {
      if (_firstPin == null) {
        // Step 1 done: ask for the same PIN again.
        await Future.delayed(const Duration(milliseconds: 200));
        setState(() {
          _firstPin = _pin;
          _pin = '';
        });
        return;
      }
      if (_pin != _firstPin) {
        _firstPin = null;
        await _wrong(context.tr('PINs do not match'));
        return;
      }
      userPin = _pin;
      await AppStorage.saveAll();
      _openApp();
      return;
    }

    // Unlock mode
    if (_pin == userPin) {
      _openApp();
    } else {
      await _wrong(context.tr('Wrong PIN'));
    }
  }

  Future<void> _openApp() async {
    setState(() => _busy = true);
    // Android only shows "Allow notifications?" until the user answers.
    await Notifier.askPermission();
    await Future.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
      (route) => false,
    );
  }

  /// Real fingerprint check with the phone's sensor (local_auth).
  /// On the emulator: Extended controls (...) > Fingerprint > Touch sensor.
  Future<void> _fingerprint() async {
    if (!AppStorage.fingerprintLogin) {
      _snack('Turn on "Login with fingerprint" in Settings first');
      return;
    }
    try {
      final auth = LocalAuthentication();
      final enrolled = await auth.getAvailableBiometrics();
      if (enrolled.isEmpty) {
        if (mounted) {
          _snack('No fingerprint saved on this phone. Add one in the phone settings.');
        }
        return;
      }
      if (!mounted) return;
      final ok = await auth.authenticate(
        localizedReason: context.tr('Touch the sensor to log in'),
        biometricOnly: true,
      );
      if (ok) {
        HapticFeedback.mediumImpact();
        _openApp();
      }
    } catch (e) {
      if (mounted) _snack('Fingerprint not available. Use your PIN.');
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.tr(message))));
  }

  Future<void> _switchAccount() async {
    await AppStorage.switchAccount();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final unlock = widget.mode == PinMode.unlock;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.navyDark, AppColors.navyLight],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 32),
              if (unlock) ...[
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/images/profile.png'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${context.tr('Welcome back')}, ${currentUser.name.split(' ').first}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStorage.phone,
                  style: const TextStyle(color: Colors.white54),
                ),
              ] else
                Image.asset('assets/images/logo.png', width: 84),
              const SizedBox(height: 28),
              Text(
                context.tr(_title),
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 20),

              // The 4 dots (they shake when the PIN is wrong).
              AnimatedBuilder(
                animation: _shake,
                builder: (context, child) => Transform.translate(
                  offset: Offset(sin(_shake.value * pi * 6) * 14, 0),
                  child: child,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 4; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _pin.length
                              ? (_error != null ? AppColors.red : AppColors.teal)
                              : Colors.transparent,
                          border: Border.all(
                            color: _error != null ? AppColors.red : Colors.white54,
                            width: 2,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 32,
                child: Center(
                  child: Text(
                    _error ?? '',
                    style: const TextStyle(color: AppColors.red),
                  ),
                ),
              ),
              const Spacer(),

              // Keypad
              _Keypad(
                onDigit: _press,
                onBackspace: _backspace,
                onFingerprint: unlock ? _fingerprint : null,
              ),
              const SizedBox(height: 12),
              if (unlock)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ForgotPinScreen(),
                        ),
                      ),
                      child: Text(
                        context.tr('Forgot PIN?'),
                        style: const TextStyle(color: AppColors.teal),
                      ),
                    ),
                    const Text('•', style: TextStyle(color: Colors.white38)),
                    TextButton(
                      onPressed: _switchAccount,
                      child: Text(
                        context.tr('Not you?'),
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  context.tr('Remember this PIN. You will use it to log in and to confirm payments.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.onDigit,
    required this.onBackspace,
    this.onFingerprint,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onFingerprint;

  Widget _key({required Widget child, VoidCallback? onTap, bool filled = true}) {
    return SizedBox(
      width: 78,
      height: 78,
      child: Material(
        color: filled ? Colors.white.withValues(alpha: 0.08) : Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Center(child: child),
        ),
      ),
    );
  }

  Widget _digit(String d) => _key(
        onTap: () => onDigit(d),
        child: Text(
          d,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    Widget row(List<Widget> keys) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: keys,
          ),
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36),
      child: Column(
        children: [
          row([_digit('1'), _digit('2'), _digit('3')]),
          row([_digit('4'), _digit('5'), _digit('6')]),
          row([_digit('7'), _digit('8'), _digit('9')]),
          row([
            _key(
              filled: false,
              onTap: onFingerprint,
              child: onFingerprint == null
                  ? const SizedBox()
                  : const Icon(Icons.fingerprint, color: AppColors.teal, size: 36),
            ),
            _digit('0'),
            _key(
              filled: false,
              onTap: onBackspace,
              child: const Icon(Icons.backspace_outlined, color: Colors.white),
            ),
          ]),
        ],
      ),
    );
  }
}
