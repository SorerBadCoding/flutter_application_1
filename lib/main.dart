import 'package:flutter/material.dart';

import 'l10n/strings.dart';
import 'data/storage.dart';
import 'screens/splash_screen.dart';
import 'services/notifier.dart';
import 'theme.dart';
import 'widgets/theme_reveal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load the saved theme, language, PIN, balances and history first.
  await AppStorage.loadAll();
  await Notifier.init(); // phone notifications
  runApp(const BankApp());
}

class BankApp extends StatelessWidget {
  const BankApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the app whenever the theme mode changes in Settings.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: appName,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: mode,
          // Makes context.tr() work on every screen, dialog and sheet.
          // ThemeRevealHost makes the "circle" theme-change animation work.
          builder: (context, child) => ThemeRevealHost(
            child: AppLanguage(notifier: appLanguage, child: child!),
          ),
          navigatorObservers: [SaveOnPopObserver()],
          home: const SplashScreen(),
        );
      },
    );
  }
}
