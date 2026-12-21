import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/more_data.dart';
import '../widgets/aba_widgets.dart';
import 'goals_screen.dart';
import 'split_bill_screen.dart';
import 'services/accounts_screen.dart';
import 'services/analytics_screen.dart';
import 'services/auto_pay_screen.dart';
import 'services/cards_screen.dart';
import 'services/cash_to_atm_screen.dart';
import 'services/exchange_screen.dart';
import 'services/favorites_screen.dart';
import 'services/gift_screen.dart';
import 'services/invite_screen.dart';
import 'services/loan_calculator_screen.dart';
import 'services/merchants_screen.dart';
import 'services/mini_apps_screen.dart';
import 'services/new_account_screen.dart';
import 'services/payments_screen.dart';
import 'services/scan_screen.dart';
import 'transfer_screen.dart';

/// Decides which screen opens when a service tile is tapped.
/// To add a new service: build its screen, then add a line here.
Future<void> openService(BuildContext context, ServiceItem item) async {
  final Widget? screen = switch (item.label) {
    'Accounts' => const AccountsScreen(),
    'Cards' => const CardsScreen(),
    'Payments' => BillerListScreen(
        title: 'Payments',
        groups: {...billerGroups, 'Government': governmentBillers},
      ),
    'ABA Scan' => const ScanScreen(),
    'Favorites' => const FavoritesScreen(),
    'ABA Merchants' => const MerchantsScreen(),
    'Mini apps' => const MiniAppsScreen(),
    'Cash to ATM' => const CashToAtmScreen(),
    'Government' => const BillerListScreen(
        title: 'Government',
        groups: {'Government services': governmentBillers},
      ),
    'Auto payments' => const AutoPayScreen(),
    'Gifts' => const GiftScreen(),
    'Analytics' => const AnalyticsScreen(),
    'New account' => const NewAccountScreen(),
    'Invite friends' => const InviteScreen(),
    'Loans' => const LoanCalculatorScreen(),
    'Exchange' => const ExchangeScreen(),
    'Savings goals' => const GoalsScreen(),
    'Split bill' => const SplitBillScreen(),
    _ => null,
  };

  if (item.label == 'Transfers') {
    await openTransfer(context);
  } else if (screen != null) {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
  } else {
    showComingSoon(context, item.label); // e.g. Navi
  }
}
