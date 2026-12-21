import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Wraps the whole app so the theme can change with a "circle reveal":
/// the new theme grows out of the button you tapped, like a ripple.
///
/// How it works:
/// 1. Take a picture of the screen (old theme).
/// 2. Switch the theme underneath.
/// 3. Show the old picture on top, with a growing hole cut in it.
final GlobalKey _boundaryKey = GlobalKey();
final GlobalKey<_ThemeRevealHostState> _hostKey = GlobalKey();

class ThemeRevealHost extends StatefulWidget {
  ThemeRevealHost({required this.child}) : super(key: _hostKey);

  final Widget child;

  @override
  State<ThemeRevealHost> createState() => _ThemeRevealHostState();
}

class _ThemeRevealHostState extends State<ThemeRevealHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  ui.Image? _oldScreen;
  Offset _center = Offset.zero;

  @override
  void dispose() {
    _controller.dispose();
    _oldScreen?.dispose();
    super.dispose();
  }

  Future<void> _switch(ThemeMode mode, Offset center) async {
    if (_controller.isAnimating || themeMode.value == mode) {
      themeMode.value = mode;
      return;
    }
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        themeMode.value = mode;
        return;
      }
      final ratio = MediaQuery.devicePixelRatioOf(context);
      final image = await boundary.toImage(pixelRatio: ratio);
      HapticFeedback.mediumImpact();
      setState(() {
        _oldScreen?.dispose();
        _oldScreen = image;
        _center = center;
      });
      themeMode.value = mode;
      await _controller.forward(from: 0);
    } catch (_) {
      themeMode.value = mode; // if the picture fails, just switch
    }
    if (mounted) {
      setState(() {
        _oldScreen?.dispose();
        _oldScreen = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final old = _oldScreen;
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        RepaintBoundary(key: _boundaryKey, child: widget.child),
        if (old != null)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => ClipPath(
                  clipper: _HoleClipper(
                    center: _center,
                    progress: Curves.easeInOut.transform(_controller.value),
                  ),
                  child: RawImage(image: old, fit: BoxFit.fill),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Everything except a circle that grows from [center].
class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper({required this.center, required this.progress});

  final Offset center;
  final double progress;

  @override
  Path getClip(Size size) {
    // Radius big enough to reach the farthest corner.
    final corners = [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ];
    final maxRadius = corners
        .map((c) => (c - center).distance)
        .reduce((a, b) => a > b ? a : b);
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addOval(Rect.fromCircle(center: center, radius: maxRadius * progress)),
    );
  }

  @override
  bool shouldReclip(_HoleClipper old) =>
      old.progress != progress || old.center != center;
}

/// Changes the theme with the circle animation, starting from the
/// middle of the widget that [context] belongs to (e.g. the tapped button).
Future<void> switchThemeWithReveal(BuildContext context, ThemeMode mode) async {
  final box = context.findRenderObject() as RenderBox?;
  final center = box != null && box.hasSize
      ? box.localToGlobal(box.size.center(Offset.zero))
      : MediaQuery.sizeOf(context).center(Offset.zero);
  final host = _hostKey.currentState;
  if (host == null) {
    themeMode.value = mode;
  } else {
    await host._switch(mode, center);
  }
}
