import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/fake_qr.dart';

Future<void> openReceive(BuildContext context) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => const ReceiveScreen()),
  );
}

/// Shows a KHQR-style card that others can scan to send you money.
class ReceiveScreen extends StatefulWidget {
  const ReceiveScreen({super.key});

  @override
  State<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends State<ReceiveScreen> {
  int _accountIndex = 0;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final account = accounts[_accountIndex];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Receive money'))),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // USD / KHR switch
          Center(
            child: Wrap(
              spacing: 8,
              children: [
                for (var i = 0; i < accounts.length; i++)
                  ChoiceChip(
                    label: Text(accounts[i].currency),
                    selected: i == _accountIndex,
                    onSelected: (_) => setState(() => _accountIndex = i),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // KHQR card
          Center(
            child: Container(
              width: 300,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 20),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 56,
                    color: AppColors.red,
                    alignment: Alignment.center,
                    child: const Text(
                      'KHQR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentUser.name.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          account.currency,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: Colors.black12, height: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 4, 28, 28),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        FakeQr(data: account.number, size: 244),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            account.currency == 'KHR' ? '៛' : '\$',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.tr('Scan to pay me'),
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.subtext, fontSize: 16),
          ),
          const SizedBox(height: 20),

          // Account number with copy button
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              title: Text(context.tr('Account number')),
              subtitle: Text(
                account.number,
                style: const TextStyle(fontSize: 18, letterSpacing: 1.5),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: account.number));
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                        SnackBar(content: Text(context.tr('Copied'))));
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            // Copies the account details so they can be pasted in a chat.
            onPressed: () {
              Clipboard.setData(ClipboardData(
                text: '${currentUser.name}\n'
                    '${context.tr('Account number')}: ${account.number} '
                    '(${account.currency})',
              ));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(context.tr(
                      'Account details copied. Paste them in a chat to share.')),
                ));
            },
            icon: const Icon(Icons.share_outlined),
            label: Text(context.tr('Share QR')),
          ),
        ],
      ),
    );
  }
}
