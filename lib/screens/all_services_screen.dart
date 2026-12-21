import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/aba_widgets.dart';
import 'service_router.dart';

/// Opens the blurred "All services" screen with a fade + slide.
void openAllServices(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, __, ___) => const AllServicesScreen(),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, -0.05), end: Offset.zero)
              .animate(animation),
          child: child,
        ),
      ),
    ),
  );
}

class AllServicesScreen extends StatelessWidget {
  const AllServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);

    Widget heading(IconData icon, String text) => Row(
          children: [
            Icon(icon, color: palette.subtext),
            const SizedBox(width: 10),
            Text(
              context.tr(text),
              style: TextStyle(
                color: palette.text,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        // Swipe up to close.
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) < -200) Navigator.of(context).pop();
        },
        child: Stack(
          children: [
            // Blurs whatever is behind this screen.
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
                child: Container(
                  color: palette.background.withValues(alpha: 0.8),
                ),
              ),
            ),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
                children: [
                  Text(
                    context.tr('All services'),
                    style: TextStyle(
                      color: palette.text,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 28),
                  heading(Icons.push_pin_outlined, 'Pinned'),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.25,
                    children: [
                      for (final item in favoriteServices)
                        BigServiceTile(
                          item: item,
                          onTap: () => openService(context, item),
                        ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  heading(Icons.grid_view, 'Others'),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 18,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                    children: [
                      for (final item in otherServices)
                        SmallServiceTile(
                          item: item,
                          onTap: () => openService(context, item),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.keyboard_arrow_up,
                        size: 44,
                        color: palette.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
