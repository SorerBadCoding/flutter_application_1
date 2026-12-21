import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';

/// Shows a small "coming soon" message at the bottom of the screen.
void showComingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(
        context.tr('{x} is coming soon', {'x': context.tr(feature)}),
      ),
    ));
}

/// An icon painted with ABA's teal gradient.
class TealIcon extends StatelessWidget {
  const TealIcon(this.icon, {super.key, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const LinearGradient(
        colors: [AppColors.teal, AppColors.tealDark],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds),
      child: Icon(icon, size: size, color: Colors.white),
    );
  }
}

/// An icon inside a thick teal circle (Payments, Favorites, Transfers).
class RingIcon extends StatelessWidget {
  const RingIcon(this.icon, {super.key, this.size = 48});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.teal, width: size * 0.1),
      ),
      child: Icon(icon, color: AppColors.teal, size: size * 0.5),
    );
  }
}

Widget serviceIcon(ServiceItem item, double size) =>
    item.ring ? RingIcon(item.icon, size: size) : TealIcon(item.icon, size: size);

/// Big black tile used in the 3x2 grid.
class BigServiceTile extends StatelessWidget {
  const BigServiceTile({super.key, required this.item, required this.onTap});

  final ServiceItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Material(
      color: palette.tile,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            serviceIcon(item, 46),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                context.tr(item.label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small tile with the label underneath (All services > Others).
class SmallServiceTile extends StatelessWidget {
  const SmallServiceTile({super.key, required this.item, required this.onTap});

  final ServiceItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Column(
      children: [
        Material(
          color: palette.tile,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: Center(child: serviceIcon(item, 30)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr(item.label),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(color: palette.subtext, fontSize: 13),
        ),
      ],
    );
  }
}

/// Wide pill button with an icon and label (shortcut row).
class ShortcutPill extends StatelessWidget {
  const ShortcutPill({super.key, required this.item, required this.onTap});

  final ServiceItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Material(
      color: palette.tile,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TealIcon(item.icon, size: 28),
              const SizedBox(width: 12),
              Text(
                context.tr(item.label),
                style: TextStyle(
                  color: palette.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bold section heading ("Mini apps", "Discover new", ...).
/// Pass the English text; it is translated automatically.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 14),
      child: Text(
        context.tr(text),
        style: TextStyle(
          color: AbaPalette.of(context).text,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// A "label ........ value" row used on receipts and detail pages.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: palette.subtext, fontSize: 15)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? palette.text,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
