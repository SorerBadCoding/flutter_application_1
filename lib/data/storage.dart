import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/strings.dart';
import '../theme.dart';
import 'extras_data.dart';
import 'mock_data.dart';
import 'more_data.dart';

/// Saves everything each time a screen closes (after a payment,
/// a card lock, a new account, a PIN change, ...).
class SaveOnPopObserver extends NavigatorObserver {
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    AppStorage.saveAll();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    AppStorage.saveAll();
  }
}

/// Saves the app's data on the phone (with shared_preferences) so it is
/// still there after closing the app: theme, language, phone, PIN,
/// balances, accounts, history, home layout, cards and favorites.
///
/// * [loadAll] runs once in main() before the app starts.
/// * [saveAll] is called after anything changes.
class AppStorage {
  static SharedPreferences? _prefs;

  /// The phone number used to log in (empty = first time on this phone).
  static String phone = '';

  /// Turned on in Settings > Login with fingerprint.
  static bool fingerprintLogin = false;

  static Future<void> loadAll() async {
    try {
      final p = _prefs = await SharedPreferences.getInstance();

      themeMode.value = ThemeMode.values[p.getInt('theme') ?? ThemeMode.dark.index];
      appLanguage.value = p.getString('language') ?? 'en';
      phone = p.getString('phone') ?? '';
      userPin = p.getString('pin') ?? '';
      fingerprintLogin = p.getBool('fingerprint') ?? false;
      homeWallpaper = p.getInt('wallpaper') ?? 0;

      final savedAccounts = p.getString('accounts');
      if (savedAccounts != null) {
        accounts
          ..clear()
          ..addAll([
            for (final a in jsonDecode(savedAccounts) as List)
              Account(
                name: a['name'],
                number: a['number'],
                balance: (a['balance'] as num).toDouble(),
                currency: a['currency'],
                isDefault: a['isDefault'] ?? false,
              ),
          ]);
      }

      final savedHistory = p.getString('history');
      if (savedHistory != null) {
        recentTransactions
          ..clear()
          ..addAll([
            for (final t in jsonDecode(savedHistory) as List)
              Transaction(
                title: t['title'],
                counterparty: t['counterparty'],
                subtitle: t['subtitle'],
                amount: (t['amount'] as num).toDouble(),
                currency: t['currency'],
                date: DateTime.parse(t['date']),
                icon: _iconFromKey(t['icon']),
                reference: t['reference'],
              ),
          ]);
      }

      final order = p.getStringList('homeTiles');
      if (order != null) {
        final byLabel = {for (final s in favoriteServices) s.label: s};
        final restored = [for (final l in order) if (byLabel[l] != null) byLabel[l]!];
        if (restored.length == favoriteServices.length) {
          homeTiles
            ..clear()
            ..addAll(restored);
        }
      }

      for (final key in homeSections.keys.toList()) {
        homeSections[key] = p.getBool('section:$key') ?? true;
      }

      for (final card in bankCards) {
        card.locked = p.getBool('card:${card.last4}:locked') ?? card.locked;
        card.onlinePayments =
            p.getBool('card:${card.last4}:online') ?? card.onlinePayments;
        card.dailyLimit = p.getDouble('card:${card.last4}:limit') ?? card.dailyLimit;
      }

      for (final a in autoPayments) {
        a.enabled = p.getBool('auto:${a.name}') ?? a.enabled;
      }

      final savedTemplates = p.getString('templates');
      if (savedTemplates != null) {
        paymentTemplates
          ..clear()
          ..addAll([
            for (final t in jsonDecode(savedTemplates) as List)
              PaymentTemplate(
                name: t['name'],
                recipient: t['recipient'],
                amount: (t['amount'] as num).toDouble(),
                icon: _iconFromKey(t['icon']),
                isBill: t['isBill'] ?? false,
              ),
          ]);
      }

      final savedGoals = p.getString('goals');
      if (savedGoals != null) {
        savingsGoals
          ..clear()
          ..addAll([
            for (final g in jsonDecode(savedGoals) as List)
              SavingsGoal(
                name: g['name'],
                target: (g['target'] as num).toDouble(),
                saved: (g['saved'] as num).toDouble(),
                iconKey: g['icon'] ?? 'phone',
                colorIndex: g['color'] ?? 0,
              ),
          ]);
      }

      final basketIds = p.getStringList('basket') ?? [];
      productBasket
        ..clear()
        ..addAll(products.where((pr) => basketIds.contains(pr.id)));
    } catch (e) {
      // If anything goes wrong, the app just starts with the demo data.
      debugPrint('Could not load saved data: $e');
    }

    // Save again whenever the theme or language changes.
    themeMode.addListener(saveAll);
    appLanguage.addListener(saveAll);
  }

  static Future<void> saveAll() async {
    final p = _prefs;
    if (p == null) return;
    try {
      await p.setInt('theme', themeMode.value.index);
      await p.setString('language', appLanguage.value);
      await p.setString('phone', phone);
      await p.setString('pin', userPin);
      await p.setBool('fingerprint', fingerprintLogin);
      await p.setInt('wallpaper', homeWallpaper);

      await p.setString(
        'accounts',
        jsonEncode([
          for (final a in accounts)
            {
              'name': a.name,
              'number': a.number,
              'balance': a.balance,
              'currency': a.currency,
              'isDefault': a.isDefault,
            },
        ]),
      );

      await p.setString(
        'history',
        jsonEncode([
          for (final t in recentTransactions.take(200))
            {
              'title': t.title,
              'counterparty': t.counterparty,
              'subtitle': t.subtitle,
              'amount': t.amount,
              'currency': t.currency,
              'date': t.date.toIso8601String(),
              'icon': _keyFromIcon(t.icon),
              'reference': t.referenceNumber,
            },
        ]),
      );

      await p.setStringList('homeTiles', [for (final s in homeTiles) s.label]);
      for (final e in homeSections.entries) {
        await p.setBool('section:${e.key}', e.value);
      }
      for (final card in bankCards) {
        await p.setBool('card:${card.last4}:locked', card.locked);
        await p.setBool('card:${card.last4}:online', card.onlinePayments);
        await p.setDouble('card:${card.last4}:limit', card.dailyLimit);
      }
      for (final a in autoPayments) {
        await p.setBool('auto:${a.name}', a.enabled);
      }
      await p.setString(
        'templates',
        jsonEncode([
          for (final t in paymentTemplates)
            {
              'name': t.name,
              'recipient': t.recipient,
              'amount': t.amount,
              'icon': _keyFromIcon(t.icon),
              'isBill': t.isBill,
            },
        ]),
      );
      await p.setString(
        'goals',
        jsonEncode([
          for (final g in savingsGoals)
            {
              'name': g.name,
              'target': g.target,
              'saved': g.saved,
              'icon': g.iconKey,
              'color': g.colorIndex,
            },
        ]),
      );
      await p.setStringList('basket', [for (final pr in productBasket) pr.id]);
    } catch (e) {
      debugPrint('Could not save data: $e');
    }
  }

  /// "Log in with another number": forget the phone and PIN.
  static Future<void> switchAccount() async {
    phone = '';
    userPin = '';
    await saveAll();
  }

  // Icons can't be saved directly, so each one gets a short name.
  static const _icons = <String, IconData>{
    'swap': Icons.swap_horiz,
    'cafe': Icons.local_cafe_outlined,
    'cafe2': Icons.local_cafe,
    'work': Icons.work_outline,
    'phone': Icons.phone_android,
    'bolt': Icons.bolt_outlined,
    'bolt2': Icons.bolt,
    'water': Icons.water_drop,
    'wifi': Icons.wifi,
    'school': Icons.school,
    'insurance': Icons.health_and_safety,
    'tax': Icons.receipt_long,
    'shield': Icons.shield,
    'traffic': Icons.traffic,
    'badge': Icons.badge,
    'shipping': Icons.local_shipping,
    'atm': Icons.local_atm,
    'gift': Icons.card_giftcard,
    'qr': Icons.qr_code_scanner,
    'store': Icons.store,
    'cart': Icons.shopping_cart,
    'restaurant': Icons.restaurant,
    'gas': Icons.local_gas_station,
    'pharmacy': Icons.local_pharmacy,
    'savings': Icons.savings,
  };

  static String _keyFromIcon(IconData icon) {
    for (final e in _icons.entries) {
      if (e.value == icon) return e.key;
    }
    return 'tax';
  }

  static IconData _iconFromKey(String? key) => _icons[key] ?? Icons.receipt_long;
}
