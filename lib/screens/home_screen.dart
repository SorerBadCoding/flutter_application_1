import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../data/more_data.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/aba_widgets.dart';
import '../widgets/celebration.dart';
import '../widgets/spending_chart.dart';
import '../widgets/theme_reveal.dart';
import '../data/storage.dart';
import '../widgets/shimmer.dart';
import 'all_services_screen.dart';
import 'history_screen.dart';
import 'navi_chat_screen.dart';
import 'customize_home_screen.dart';
import 'notifications_sheet.dart';
import 'receive_screen.dart';
import 'service_router.dart';
import 'services/cards_screen.dart';
import 'services/mini_apps_screen.dart';
import 'transfer_screen.dart';
import 'wallpaper_screen.dart';

/// The home screen, designed after the ABA Mobile app.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showBalance = false; // ABA hides the balance by default
  final _accountController = PageController();
  final _promoController = PageController(viewportFraction: 0.92);

  /// True for a moment after opening the app: shows grey "skeleton" boxes
  /// (shimmer) like real banking apps do while loading.
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  /// Pull down to refresh: pretend to reload balances from the bank.
  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    await AppStorage.saveAll();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(context.tr('Balances updated')),
        duration: const Duration(seconds: 1),
      ));
  }

  @override
  void dispose() {
    _accountController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning!';
    if (hour < 18) return 'Good afternoon!';
    return 'Good evening!';
  }

  /// Opens another screen, then refreshes (balances may have changed).
  Future<void> _openThenRefresh(Future<void> Function() open) async {
    await open();
    if (mounted) setState(() {});
  }

  /// Pushes [screen] and refreshes when coming back.
  Future<void> _push(Widget screen) => _openThenRefresh(() => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => screen)));

  bool _section(String name) => homeSections[name] ?? true;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: palette.background,
        floatingActionButton: _AskNaviButton(onTap: () => _push(const NaviChatScreen())),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: _loading
            ? HomeSkeleton(palette: palette)
            : RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.teal,
          child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 110),
          children: [
            _buildTopPanel(palette),

            // Notifications & promotions
            if (_section('Notifications & promotions')) ...[
            const SectionTitle('Notifications & promotions'),
            SizedBox(
              height: 170,
              child: PageView.builder(
                controller: _promoController,
                padEnds: false,
                itemCount: promos.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: _PromoCard(promo: promos[i]),
                ),
              ),
            ),
            ],

            // Mini apps
            if (_section('Mini apps')) ...[
            const SectionTitle('Mini apps'),
            Container(
              height: 128,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: palette.panel,
                borderRadius: BorderRadius.circular(28),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(16),
                itemCount: miniApps.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _MiniAppTile(
                  app: miniApps[i],
                  onTap: () => openMiniApp(context, miniApps[i]),
                ),
              ),
            ),
            ],

            // Discover new
            if (_section('Discover new')) ...[
            const SectionTitle('Discover new'),
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: discoverItems.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _DiscoverCard(
                  item: discoverItems[i],
                  onTap: () {
                    if (i == 0) {
                      // Light / Dark mode card actually switches the theme.
                      switchThemeWithReveal(
                          context, isDark ? ThemeMode.light : ThemeMode.dark);
                    } else if (i == 1) {
                      _push(const CustomizeHomeScreen());
                    } else {
                      _push(const WallpaperScreen());
                    }
                  },
                ),
              ),
            ),
            ],

            // Frequent payments
            if (_section('Frequent payments')) ...[
            const SectionTitle('Frequent payments'),
            Container(
              height: 172,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: palette.panel,
                borderRadius: BorderRadius.circular(28),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                itemCount: frequentContacts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _ContactTile(
                  contact: frequentContacts[i],
                  onTap: () => _openThenRefresh(() =>
                      openTransfer(context, to: frequentContacts[i].name)),
                ),
              ),
            ),
            ],

            // Spending analytics
            if (_section('Spending analytics')) ...[
              const SectionTitle('Spending analytics'),
              GestureDetector(
                onTap: () => _push(const HistoryScreen()),
                child: _SpendingCard(palette: palette),
              ),
            ],

            // Customize home
            const SizedBox(height: 28),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _push(const CustomizeHomeScreen()),
                icon: const Icon(Icons.rocket_launch_outlined),
                label: Text(context.tr('Customize home')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE6EBEF),
                  foregroundColor: AppColors.navyDark,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  /// The rounded top part: icons, greeting, account card, service grid.
  Widget _buildTopPanel(AbaPalette palette) {
    // Custom wallpaper (only in dark mode, so text stays readable).
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark && homeWallpaper != 0
        ? wallpapers[homeWallpaper]
        : [palette.backgroundTop, palette.panel];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top-right icons
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _HeaderIcon(
                    icon: Icons.chat_bubble_outline,
                    onTap: () => _push(const NaviChatScreen()),
                  ),
                  _HeaderIcon(
                    icon: Icons.notifications_none,
                    showDot: true,
                    onTap: () => showNotificationsSheet(context),
                  ),
                  _HeaderIcon(
                    icon: Icons.account_balance_wallet_outlined,
                    onTap: () => _push(const CardsScreen()),
                  ),
                  const SizedBox(width: 6),
                  Material(
                    color: AppColors.red,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => openReceive(context),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(Icons.qr_code_2, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Greeting
              Row(
                children: [
                  _Avatar(initials: currentUser.initials),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(_greeting),
                        style: TextStyle(color: palette.subtext, fontSize: 18),
                      ),
                      Text(
                        currentUser.name.split(' ').first,
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Account cards (swipe left/right)
              SizedBox(
                height: 180,
                child: PageView.builder(
                  controller: _accountController,
                  itemCount: accounts.length,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _AccountCard(
                      account: accounts[i],
                      showBalance: _showBalance,
                      onToggle: () =>
                          setState(() => _showBalance = !_showBalance),
                      onReceive: () => openReceive(context),
                      onSend: () =>
                          _openThenRefresh(() => openTransfer(context)),
                      onAnalytics: () =>
                          showNotificationsSheet(context, initialTab: 1),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3 x 2 grid of big tiles
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.25,
                children: [
                  for (final item in homeTiles)
                    BigServiceTile(
                      item: item,
                      onTap: () =>
                          _openThenRefresh(() => openService(context, item)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: palette.divider, height: 1),
              const SizedBox(height: 16),

              // Shortcut row
              SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: shortcutServices.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => ShortcutPill(
                    item: shortcutServices[i],
                    onTap: () => _openThenRefresh(
                        () => openService(context, shortcutServices[i])),
                  ),
                ),
              ),

              // Handle: tap or pull down to open All services
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => openAllServices(context),
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) > 200) {
                    openAllServices(context);
                  }
                },
                child: SizedBox(
                  height: 44,
                  child: Center(
                    child: Container(
                      width: 64,
                      height: 5,
                      decoration: BoxDecoration(
                        color: palette.text,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small pieces of the home screen.

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, size: 28, color: AbaPalette.of(context).text),
          if (showDot)
            Positioned(
              right: -1,
              top: -2,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.tealDark,
            backgroundImage: AssetImage('assets/images/profile.png'),
          ),
        ),
        Positioned(
          right: 2,
          top: 2,
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.showBalance,
    required this.onToggle,
    required this.onReceive,
    required this.onSend,
    required this.onAnalytics,
  });

  final Account account;
  final bool showBalance;
  final VoidCallback onToggle;
  final VoidCallback onReceive;
  final VoidCallback onSend;
  final VoidCallback onAnalytics;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.tile,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Faint diagonal shape in the background, like ABA's card.
          Positioned(
            right: -60,
            top: -20,
            bottom: -80,
            child: Transform.rotate(
              angle: 0.6,
              child: Container(
                width: 220,
                decoration: BoxDecoration(
                  color: palette.text.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Blurred when hidden, like the real app.
                    ImageFiltered(
                      enabled: !showBalance,
                      imageFilter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
                      // Counts up from 0 each time the balance is shown.
                      child: CountUpText(
                        key: ValueKey('${account.number}-$showBalance'),
                        value: account.balance,
                        format: (v) => formatMoney(v, account.currency),
                        style: TextStyle(
                          color: palette.text,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Material(
                      color: palette.text.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onToggle();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            showBalance
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: palette.text.withValues(alpha: 0.8),
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (account.isDefault) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.teal.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          context.tr('Default'),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        context.tr(account.name),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: palette.subtext, fontSize: 18),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Glass buttons: see-through pills with white icons.
                Row(
                  children: [
                    Expanded(
                      child: _GlassButton(
                        icon: Icons.south_west,
                        label: context.tr('Receive'),
                        onTap: onReceive,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _GlassButton(
                        icon: Icons.north_east,
                        label: context.tr('Send'),
                        onTap: onSend,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _GlassButton(
                        icon: Icons.bar_chart,
                        label: context.tr('Analytics'),
                        onTap: onAnalytics,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A see-through "glass" pill button with a white icon and label.
class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Material(
      color: palette.text.withValues(alpha: 0.09),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.text.withValues(alpha: 0.12)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: palette.text),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.promo});

  final Promo promo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: promo.colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  context.tr(promo.title),
                  style: TextStyle(
                    color: promo.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr(promo.highlight),
                  style: TextStyle(
                    color: promo.accent,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          Icon(promo.icon, size: 84, color: promo.accent.withValues(alpha: 0.8)),
        ],
      ),
    );
  }
}

class _MiniAppTile extends StatelessWidget {
  const _MiniAppTile({required this.app, required this.onTap});

  final MiniApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 84,
        child: Column(
          children: [
            Container(
              width: 76,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(app.icon, color: app.color, size: 30),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr(app.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AbaPalette.of(context).subtext,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverCard extends StatelessWidget {
  const _DiscoverCard({required this.item, required this.onTap});

  final DiscoverItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.teal, width: 3),
          gradient: LinearGradient(
            colors: item.colors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Icon(item.icon, size: 64, color: Colors.white70),
              ),
            ),
            Text(
              context.tr(item.title),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.contact, required this.onTap});

  final Contact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    return Material(
      color: palette.tile,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.navy,
                  border: Border.all(color: palette.text, width: 1.5),
                ),
                child: Text(
                  contact.initials,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                contact.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: palette.text,
                  fontSize: 17,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpendingCard extends StatelessWidget {
  const _SpendingCard({required this.palette});

  final AbaPalette palette;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = now.day.clamp(1, dailySpending.length);
    // Only show days up to today.
    final values = [
      for (var i = 0; i < dailySpending.length; i++)
        i < today ? dailySpending[i] : 0.0,
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
      decoration: BoxDecoration(
        color: palette.tile,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Spending in {month}',
                {'month': monthName(context, now.month)}),
            style: TextStyle(
              color: palette.text,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 170,
            child: SpendingChart(
              values: values,
              today: today,
              barColor: AppColors.teal,
              labelColor: palette.subtext,
              gridColor: palette.divider,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              context.tr('Last updated: 2 hours ago'),
              style: TextStyle(color: palette.subtext),
            ),
          ),
        ],
      ),
    );
  }
}

class _AskNaviButton extends StatelessWidget {
  const _AskNaviButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1B1F3A),
      shape: const StadiumBorder(),
      elevation: 6,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 24, 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD9D2FF), Color(0xFF8C7BFF)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.smart_toy, color: Color(0xFF3A2F8F)),
              ),
              const SizedBox(width: 14),
              Text(
                context.tr('Ask Navi'),
                style: const TextStyle(
                  color: AppColors.navi,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
