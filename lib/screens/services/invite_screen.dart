import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/payment_flow.dart';

/// Invite friends with a referral code.
class InviteScreen extends StatelessWidget {
  const InviteScreen({super.key});

  void _copy(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.tr('Copied'))));
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final message = context.tr(
      'Join me on ABA Clone! Use my code {code} to get \$5.',
      {'code': referralCode},
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Invite friends'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ServiceHeader(
            icon: Icons.group_add,
            color: AppColors.teal,
            title: 'Invite friends, get \$5 each',
            subtitle: 'You and your friend both get \$5 after their first transfer',
          ),
          const SizedBox(height: 24),
          // Code card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.teal, width: 2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Your code'),
                        style: TextStyle(color: palette.subtext),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        referralCode,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => _copy(context, referralCode),
                  icon: const Icon(Icons.copy),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          for (final (i, step) in const [
            (1, 'Share your code with a friend'),
            (2, 'Your friend opens an account with the code'),
            (3, 'You both get \$5 after their first transfer'),
          ])
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.teal,
                child: Text('$i', style: const TextStyle(color: Colors.white)),
              ),
              title: Text(context.tr(step)),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _copy(context, message),
            icon: const Icon(Icons.share_outlined),
            label: Text(context.tr('Copy invite message')),
          ),
        ],
      ),
    );
  }
}
