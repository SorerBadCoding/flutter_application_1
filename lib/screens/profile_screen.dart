import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import 'pin_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _logout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Log out?')),
        content: Text(context.tr('You will need your PIN to log in again.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.tr('Cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              // Go back to the PIN pad and clear all previous screens.
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const PinScreen(mode: PinMode.unlock),
                ),
                (route) => false,
              );
            },
            child: Text(context.tr('Log out')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Profile'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Center(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColors.teal,
                shape: BoxShape.circle,
              ),
              child: const CircleAvatar(
                radius: 48,
                backgroundImage: AssetImage('assets/images/profile.png'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            currentUser.name,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            context.tr('Customer since {x}', {'x': currentUser.memberSince}),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // Personal info
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text(context.tr('Phone')),
                  subtitle: Text(currentUser.phone),
                ),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: Text(context.tr('Email')),
                  subtitle: Text(currentUser.email),
                ),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(context.tr('Address')),
                  subtitle: Text(context.tr(currentUser.address)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Accounts
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final account in accounts)
                  ListTile(
                    leading: const Icon(Icons.account_balance_wallet_outlined),
                    title: Text(context.tr(account.name)),
                    subtitle: Text(account.number),
                    trailing: Text(
                      formatMoney(account.balance, account.currency),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout, color: AppColors.accent),
            label: Text(
              context.tr('Log out'),
              style: const TextStyle(color: AppColors.accent),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              side: const BorderSide(color: AppColors.accent),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
