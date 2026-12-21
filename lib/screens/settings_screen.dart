import 'package:flutter/material.dart';

import '../data/storage.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/theme_reveal.dart';
import 'change_pin_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme switching (required by the assignment)
          Text(context.tr('Appearance'), style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Theme')),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: themeMode,
                    builder: (context, mode, _) {
                      return SizedBox(
                        width: double.infinity,
                        // Builder gives a context for the button's position,
                        // so the circle animation starts from it.
                        child: Builder(builder: (buttonContext) => SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: const Icon(Icons.light_mode_outlined),
                              label: Text(context.tr('Light')),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: const Icon(Icons.dark_mode_outlined),
                              label: Text(context.tr('Dark')),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: const Icon(Icons.phone_android),
                              label: Text(context.tr('System')),
                            ),
                          ],
                          selected: {mode},
                          onSelectionChanged: (selection) {
                            switchThemeWithReveal(
                                buttonContext, selection.first);
                          },
                        )),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Language switching
                  Text(context.tr('Language')),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'en',
                          icon: Text('🇬🇧'),
                          label: Text('English'),
                        ),
                        ButtonSegment(
                          value: 'km',
                          icon: Text('🇰🇭'),
                          label: Text('ខ្មែរ'),
                        ),
                      ],
                      selected: {AppLanguage.of(context)},
                      onSelectionChanged: (selection) {
                        appLanguage.value = selection.first;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          Text(context.tr('Security & notifications'),
              style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(context.tr('Push notifications')),
                  value: _notifications,
                  onChanged: (v) => setState(() => _notifications = v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint),
                  title: Text(context.tr('Login with fingerprint')),
                  value: AppStorage.fingerprintLogin,
                  onChanged: (v) {
                    setState(() => AppStorage.fingerprintLogin = v);
                    AppStorage.saveAll();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.password),
                  title: Text(context.tr('Change PIN')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ChangePinScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text(context.tr('About'), style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(context.tr('App version')),
              subtitle: const Text('1.0.0'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: appName,
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(
                  Icons.account_balance,
                  color: AppColors.primary,
                ),
                children: [
                  Text(context.tr('A student project: Clone a Beautiful App.')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
