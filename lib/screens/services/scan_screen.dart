import 'package:flutter/material.dart';

import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../receive_screen.dart';
import 'merchants_screen.dart';

/// ABA Scan. The camera is simulated: a scan line moves inside the frame
/// and "Simulate scan" pretends to read a shop's KHQR code.
/// (A real app would use a camera package such as mobile_scanner.)
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _line = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  void _simulateScan() {
    final merchant = merchants[DateTime.now().second % merchants.length];
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PayMerchantScreen(merchant: merchant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const frame = 260.0;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(context.tr('ABA Scan')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: SizedBox(
                  width: frame,
                  height: frame,
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: AppColors.teal, width: 4),
                        ),
                      ),
                      // Moving scan line
                      AnimatedBuilder(
                        animation: _line,
                        builder: (context, _) => Positioned(
                          left: 16,
                          right: 16,
                          top: 16 + (frame - 36) * _line.value,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.teal,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.teal.withValues(alpha: 0.7),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                context.tr('Point your camera at a KHQR code'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('Camera is simulated in this demo'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _simulateScan,
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(context.tr('Simulate scan')),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => openReceive(context),
                icon: const Icon(Icons.qr_code_2, color: Colors.white),
                label: Text(
                  context.tr('My QR'),
                  style: const TextStyle(color: Colors.white),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: Colors.white38),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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
