import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/more_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/aba_widgets.dart';

/// Reorder the 6 big home tiles (drag) and show/hide home sections.
class CustomizeHomeScreen extends StatefulWidget {
  const CustomizeHomeScreen({super.key});

  @override
  State<CustomizeHomeScreen> createState() => _CustomizeHomeScreenState();
}

class _CustomizeHomeScreenState extends State<CustomizeHomeScreen> {
  void _reset() {
    setState(() {
      homeTiles
        ..clear()
        ..addAll(favoriteServices);
      homeSections.updateAll((_, __) => true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final headingStyle = TextStyle(
      color: palette.text,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Customize home')),
        actions: [
          TextButton(
            onPressed: _reset,
            child: Text(
              context.tr('Reset'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.tr('Main services'), style: headingStyle),
          const SizedBox(height: 4),
          Text(
            context.tr('Hold and drag to change the order'),
            style: TextStyle(color: palette.subtext),
          ),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorder: (oldIndex, newIndex) => setState(() {
                if (newIndex > oldIndex) newIndex--;
                homeTiles.insert(newIndex, homeTiles.removeAt(oldIndex));
              }),
              children: [
                for (final item in homeTiles)
                  ListTile(
                    key: ValueKey(item.label),
                    leading: SizedBox(
                      width: 40,
                      child: Center(child: serviceIcon(item, 30)),
                    ),
                    title: Text(context.tr(item.label)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(context.tr('Sections'), style: headingStyle),
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final section in homeSections.keys)
                  SwitchListTile(
                    title: Text(context.tr(section)),
                    value: homeSections[section]!,
                    onChanged: (v) => setState(() => homeSections[section] = v),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
