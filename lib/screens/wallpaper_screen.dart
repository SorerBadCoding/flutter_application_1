import 'package:flutter/material.dart';

import '../data/more_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';

/// Pick a colour for the top of the home screen.
class WallpaperScreen extends StatefulWidget {
  const WallpaperScreen({super.key});

  @override
  State<WallpaperScreen> createState() => _WallpaperScreenState();
}

class _WallpaperScreenState extends State<WallpaperScreen> {
  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Set your own wallpaper'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!isDark)
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: Text(context.tr('Wallpapers show in dark mode')),
                trailing: TextButton(
                  onPressed: () => themeMode.value = ThemeMode.dark,
                  child: Text(context.tr('Dark')),
                ),
              ),
            ),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.6,
            children: [
              for (var i = 0; i < wallpapers.length; i++)
                GestureDetector(
                  onTap: () => setState(() => homeWallpaper = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: i == homeWallpaper
                            ? AppColors.teal
                            : palette.divider,
                        width: i == homeWallpaper ? 4 : 1,
                      ),
                      gradient: LinearGradient(
                        colors: wallpapers[i],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: i == homeWallpaper
                        ? const Center(
                            child: Icon(Icons.check_circle,
                                color: Colors.white, size: 36),
                          )
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
