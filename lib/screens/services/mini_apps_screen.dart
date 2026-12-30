import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../data/more_data.dart';
import '../../l10n/strings.dart';
import '../../theme.dart';
import '../../widgets/payment_flow.dart';
import 'payments_screen.dart';

Future<void> openMiniApp(BuildContext context, MiniApp app) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => MiniAppScreen(app: app)),
  );
}

/// Grid of all mini apps.
class MiniAppsScreen extends StatelessWidget {
  const MiniAppsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Mini apps'))),
      body: GridView.count(
        crossAxisCount: 3,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
        children: [
          for (final app in miniApps)
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => openMiniApp(context, app),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 64,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(app.icon, color: app.color, size: 34),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr(app.label),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: palette.text),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One mini app. Bill-type apps go to the payment screen;
/// Fast Express can "track" a parcel.
class MiniAppScreen extends StatefulWidget {
  const MiniAppScreen({super.key, required this.app});

  final MiniApp app;

  @override
  State<MiniAppScreen> createState() => _MiniAppScreenState();
}

class _MiniAppScreenState extends State<MiniAppScreen> {
  final _trackingController = TextEditingController();
  bool _tracked = false;

  @override
  void dispose() {
    _trackingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final palette = AbaPalette.of(context);
    final billerName = miniAppBiller[app.label];
    final biller = billerName == null ? null : findBiller(billerName);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(app.label)),
        backgroundColor: app.color,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ServiceHeader(
            icon: app.icon,
            color: app.color,
            title: app.label,
            subtitle: miniAppInfo[app.label],
          ),
          const SizedBox(height: 28),
          if (biller != null)
            FilledButton.icon(
              onPressed: () => openPayBill(context, biller),
              icon: const Icon(Icons.payments_outlined),
              label: Text(context.tr('Pay now')),
            )
          else if (app.label == 'Fast Express') ...[
            TextField(
              controller: _trackingController,
              decoration: InputDecoration(
                labelText: context.tr('Tracking number'),
                prefixIcon: const Icon(Icons.local_shipping_outlined),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => setState(() =>
                  _tracked = _trackingController.text.trim().isNotEmpty),
              child: Text(context.tr('Track parcel')),
            ),
            if (_tracked) ...[
              const SizedBox(height: 20),
              for (final (step, done) in const [
                ('Picked up in Phnom Penh', true),
                ('On the way', true),
                ('Arrived at Siem Reap branch', true),
                ('Ready for pickup', false),
              ])
                ListTile(
                  leading: Icon(
                    done ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: done ? AppColors.green : palette.subtext,
                  ),
                  title: Text(context.tr(step)),
                ),
            ],
          ] else
            FilledButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(context.tr(app.label)),
                  content: Text(context.tr(
                      'In the real app, this opens the partner\'s service inside the bank app.')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(context.tr('OK')),
                    ),
                  ],
                ),
              ),
              icon: const Icon(Icons.open_in_new),
              label: Text(context.tr('Open service')),
            ),
        ],
      ),
    );
  }
}
