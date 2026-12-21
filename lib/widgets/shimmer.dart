import 'package:flutter/material.dart';

import '../theme.dart';

/// A light band that sweeps across its child, like a loading skeleton.
/// Made with an AnimationController + gradient, so no package is needed.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF22384C) : const Color(0xFFE1E6EB);
    final shine = isDark ? const Color(0xFF34506A) : const Color(0xFFF5F7F9);

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final x = _controller.value * 3 - 1.5; // moves from left to right
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            colors: [base, shine, base],
            stops: const [0.35, 0.5, 0.65],
            begin: Alignment(x - 1, -0.3),
            end: Alignment(x + 1, 0.3),
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}

/// A grey rounded box used inside [Shimmer].
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 12,
    this.circle = false,
  });

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// The skeleton shown on the home screen for a moment after login.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key, required this.palette});

  final AbaPalette palette;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Shimmer(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SkeletonBox(height: 40, circle: true),
                  SizedBox(width: 12),
                  SkeletonBox(height: 40, circle: true),
                  SizedBox(width: 12),
                  SkeletonBox(height: 40, circle: true),
                ],
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  SkeletonBox(height: 64, circle: true),
                  SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 120, height: 16),
                      SizedBox(height: 8),
                      SkeletonBox(width: 170, height: 22),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const SkeletonBox(width: double.infinity, height: 150, radius: 24),
              const SizedBox(height: 24),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: [
                  for (var i = 0; i < 6; i++) const SkeletonBox(height: 90, radius: 20),
                ],
              ),
              const SizedBox(height: 24),
              const SkeletonBox(width: 180, height: 20),
              const SizedBox(height: 12),
              const SkeletonBox(width: double.infinity, height: 120, radius: 24),
            ],
          ),
        ),
      ),
    );
  }
}
