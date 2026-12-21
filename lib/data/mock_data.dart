import 'package:flutter/material.dart';

/// Fake data so the app works without a backend.

class UserProfile {
  final String name;
  final String phone;
  final String email;
  final String address;
  final String memberSince;

  const UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.memberSince,
  });

  String get initials =>
      name.split(' ').where((p) => p.isNotEmpty).map((p) => p[0]).take(2).join();
}

class Account {
  final String name;
  final String number;
  double balance; // not final: transfers change it
  final String currency; // 'USD' or 'KHR'
  final bool isDefault;

  Account({
    required this.name,
    required this.number,
    required this.balance,
    required this.currency,
    this.isDefault = false,
  });
}

/// A service button (Accounts, Cards, Payments, ...).
/// ring = true draws the icon inside a teal circle, like ABA.
class ServiceItem {
  final String label;
  final IconData icon;
  final bool ring;

  const ServiceItem(this.label, this.icon, {this.ring = false});
}

class Promo {
  final String title;
  final String highlight;
  final IconData icon;
  final List<Color> colors;
  final Color accent;
  final Color textColor;

  const Promo({
    required this.title,
    required this.highlight,
    required this.icon,
    required this.colors,
    required this.accent,
    required this.textColor,
  });
}

class MiniApp {
  final String label;
  final IconData icon;
  final Color color;

  const MiniApp(this.label, this.icon, this.color);
}

class DiscoverItem {
  final String title;
  final IconData icon;
  final List<Color> colors;

  const DiscoverItem(this.title, this.icon, this.colors);
}

class Contact {
  final String name;

  const Contact(this.name);

  String get initials =>
      name.split(' ').where((p) => p.isNotEmpty).map((p) => p[0]).take(2).join();
}

class BankNotification {
  final String title;
  final String body;
  final DateTime date;
  final IconData icon;
  final String category; // 'important' or 'messages'

  const BankNotification({
    required this.title,
    required this.body,
    required this.date,
    required this.icon,
    required this.category,
  });
}

class Transaction {
  final String title;
  final String? counterparty; // e.g. "Vanna" in "Transfer to Vanna"
  final String subtitle;
  final double amount; // negative = money out, positive = money in
  final String currency;
  final DateTime date;
  final IconData icon;
  final String? reference;

  const Transaction({
    required this.title,
    this.counterparty,
    required this.subtitle,
    required this.amount,
    required this.currency,
    required this.date,
    required this.icon,
    this.reference,
  });

  /// A reference number like ABA's "FT12345678".
  String get referenceNumber =>
      reference ?? 'FT${(date.millisecondsSinceEpoch ~/ 1000) % 100000000}';
}

/// The PIN typed on the login screen. The transfer screen checks it.
String userPin = '';

class BankProduct {
  final String id;
  final String name;
  final String category; // Cards, Deposits, Loans
  final String shortDescription;
  final String description;
  final String highlight; // e.g. interest rate or fee
  final IconData icon;
  final Color color;
  final List<String> features;

  const BankProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.shortDescription,
    required this.description,
    required this.highlight,
    required this.icon,
    required this.color,
    required this.features,
  });
}

// ---------------------------------------------------------------------------

const currentUser = UserProfile(
  name: 'Sok Dara',
  phone: '+855 12 345 678',
  email: 'sok.dara@example.com',
  address: 'Phnom Penh, Cambodia',
  memberSince: '2021',
);

final List<Account> accounts = [
  Account(
    name: 'Mobile Savings',
    number: '000 123 456',
    balance: 1250.75,
    currency: 'USD',
    isDefault: true,
  ),
  Account(
    name: 'Riel Savings',
    number: '000 987 654',
    balance: 2450000,
    currency: 'KHR',
  ),
];

// The 6 big tiles on the home screen.
const favoriteServices = [
  ServiceItem('Accounts', Icons.account_balance_wallet),
  ServiceItem('Cards', Icons.credit_card),
  ServiceItem('Payments', Icons.attach_money, ring: true),
  ServiceItem('ABA Scan', Icons.qr_code_scanner),
  ServiceItem('Favorites', Icons.star, ring: true),
  ServiceItem('Transfers', Icons.swap_horiz, ring: true),
];

// The row of wide buttons under the grid.
const shortcutServices = [
  ServiceItem('Savings goals', Icons.savings),
  ServiceItem('Split bill', Icons.call_split),
  ServiceItem('ABA Merchants', Icons.storefront),
  ServiceItem('Mini apps', Icons.widgets),
  ServiceItem('Cash to ATM', Icons.local_atm),
  ServiceItem('Government', Icons.account_balance),
];

// Everything else, shown on the "All services" screen.
const otherServices = [
  ServiceItem('Savings goals', Icons.savings),
  ServiceItem('Split bill', Icons.call_split),
  ServiceItem('ABA Merchants', Icons.storefront),
  ServiceItem('Mini apps', Icons.widgets),
  ServiceItem('Cash to ATM', Icons.local_atm),
  ServiceItem('Government', Icons.account_balance),
  ServiceItem('Auto payments', Icons.event_repeat),
  ServiceItem('Gifts', Icons.card_giftcard),
  ServiceItem('Analytics', Icons.bar_chart),
  ServiceItem('Navi', Icons.smart_toy),
  ServiceItem('New account', Icons.edit_note),
  ServiceItem('Invite friends', Icons.group),
  ServiceItem('Loans', Icons.payments),
  ServiceItem('Exchange', Icons.currency_exchange),
];

const promos = [
  Promo(
    title: 'Buy travel insurance online',
    highlight: 'Get a \$5 gift voucher',
    icon: Icons.flight_takeoff,
    colors: [Color(0xFFFDF6E9), Color(0xFFF3E3C3)],
    accent: Color(0xFFE0A100),
    textColor: Color(0xFF2B2B2B),
  ),
  Promo(
    title: 'Pay with ABA Scan',
    highlight: 'Up to 5% cashback',
    icon: Icons.qr_code_scanner,
    colors: [Color(0xFF1B6E92), Color(0xFF0C1A26)],
    accent: Color(0xFF4FB8D6),
    textColor: Colors.white,
  ),
  Promo(
    title: 'New Visa Platinum card',
    highlight: 'No annual fee',
    icon: Icons.credit_card,
    colors: [Color(0xFF3A1F5C), Color(0xFF14283A)],
    accent: Color(0xFFC9A7FF),
    textColor: Colors.white,
  ),
];

const miniApps = [
  MiniApp('NSSF', Icons.shield, Color(0xFF2E7D32)),
  MiniApp('Fast Express', Icons.local_shipping, Color(0xFFE53935)),
  MiniApp('Tax (GDT)', Icons.receipt_long, Color(0xFF1565C0)),
  MiniApp('E-Visa', Icons.flight, Color(0xFFFB8C00)),
  MiniApp('EDC Bills', Icons.bolt, Color(0xFFF9A825)),
  MiniApp('Water Bills', Icons.water_drop, Color(0xFF00ACC1)),
];

const discoverItems = [
  DiscoverItem('Light / Dark mode', Icons.dark_mode,
      [Color(0xFF1D2B64), Color(0xFF0C1A26)]),
  DiscoverItem('Arrange services your way', Icons.dashboard_customize,
      [Color(0xFF8EC5D6), Color(0xFF1B4D63)]),
  DiscoverItem('Set your own wallpaper', Icons.wallpaper,
      [Color(0xFF3D6E8F), Color(0xFF14283A)]),
];

const frequentContacts = [
  Contact('Vanna Chea'),
  Contact('Sreyneang Kim'),
  Contact('Rithy Long'),
];

// Money spent each day of the month (for the bar chart).
const dailySpending = <double>[
  8, 2, 1, 5, 6, 1.5, 1.5, 0, 1.5, 2.5, 28, 20, 0.5, 0, 2.5, 2, //
  0, 1, 1, 0, 0.8, 4, 3, 6, 0, 2, 5, 1, 0, 3, 2,
];

final List<BankNotification> bankNotifications = [
  BankNotification(
    title: 'New login detected',
    body: 'Your account was opened on a new device. '
        'If this was not you, please contact us right away.',
    date: DateTime(2026, 12, 20, 9, 5),
    icon: Icons.phonelink_lock,
    category: 'important',
  ),
  BankNotification(
    title: 'Payment declined',
    body: 'VISA *1234 has insufficient funds for a 2.74 USD payment '
        'at an online store. Please check and try again.',
    date: DateTime(2026, 12, 13, 14, 21),
    icon: Icons.storefront,
    category: 'important',
  ),
  BankNotification(
    title: 'Year-end promotion',
    body: 'Get up to 5% cashback when you pay with ABA Scan '
        'until 31 December.',
    date: DateTime(2026, 12, 18, 10, 0),
    icon: Icons.campaign,
    category: 'messages',
  ),
  BankNotification(
    title: 'Holiday schedule',
    body: 'Branches will be closed on 1 January. '
        'Mobile banking works 24/7.',
    date: DateTime(2026, 12, 15, 8, 0),
    icon: Icons.event,
    category: 'messages',
  ),
];

final List<Transaction> recentTransactions = [
  Transaction(
    title: 'Coffee Shop',
    subtitle: 'Payment via QR',
    amount: -3.50,
    currency: 'USD',
    date: DateTime(2026, 12, 20, 8, 15),
    icon: Icons.local_cafe_outlined,
  ),
  Transaction(
    title: 'Salary',
    subtitle: 'From: Company Co., Ltd',
    amount: 650.00,
    currency: 'USD',
    date: DateTime(2026, 12, 19, 17, 0),
    icon: Icons.work_outline,
  ),
  Transaction(
    title: 'Mobile Top-up',
    subtitle: 'Smart 012 345 678',
    amount: -5.00,
    currency: 'USD',
    date: DateTime(2026, 12, 18, 12, 40),
    icon: Icons.phone_android,
  ),
  Transaction(
    title: 'Transfer to',
    counterparty: 'Vanna Chea',
    subtitle: 'Lunch money',
    amount: -40000,
    currency: 'KHR',
    date: DateTime(2026, 12, 17, 13, 5),
    icon: Icons.swap_horiz,
  ),
  Transaction(
    title: 'Electricity Bill',
    subtitle: 'EDC payment',
    amount: -27.80,
    currency: 'USD',
    date: DateTime(2026, 12, 15, 9, 30),
    icon: Icons.bolt_outlined,
  ),
];

const productCategories = ['All', 'Cards', 'Deposits', 'Loans'];

const products = [
  BankProduct(
    id: 'visa-classic',
    name: 'Visa Classic Debit',
    category: 'Cards',
    shortDescription: 'Pay anywhere Visa is accepted',
    description:
        'A debit card linked to your account. Shop online, pay in stores '
        'and withdraw cash at ATMs worldwide.',
    highlight: 'Free first year',
    icon: Icons.credit_card,
    color: Color(0xFF1E88E5),
    features: [
      'Contactless payments',
      'Works with online shopping',
      'Instant card lock in the app',
      'Withdraw at any ATM worldwide',
    ],
  ),
  BankProduct(
    id: 'mc-platinum',
    name: 'Mastercard Platinum',
    category: 'Cards',
    shortDescription: 'Premium card with travel perks',
    description:
        'A premium credit card with airport lounge access, travel insurance '
        'and cashback on everyday spending.',
    highlight: '1% cashback',
    icon: Icons.workspace_premium_outlined,
    color: Color(0xFF424242),
    features: [
      'Airport lounge access',
      'Travel insurance included',
      '1% cashback on purchases',
      'Up to 45 days interest-free',
    ],
  ),
  BankProduct(
    id: 'fixed-deposit',
    name: 'Fixed Deposit',
    category: 'Deposits',
    shortDescription: 'Lock your savings, earn more',
    description:
        'Put money aside for a fixed term and earn a higher interest rate '
        'than a regular savings account.',
    highlight: 'Up to 6.25% p.a.',
    icon: Icons.savings_outlined,
    color: Color(0xFF00897B),
    features: [
      'Terms from 1 to 60 months',
      'Interest paid monthly or at maturity',
      'Open directly in the app',
      'USD and KHR available',
    ],
  ),
  BankProduct(
    id: 'smart-saving',
    name: 'Smart Saving',
    category: 'Deposits',
    shortDescription: 'Save a little every month',
    description:
        'Set up an automatic monthly transfer and build your savings '
        'without thinking about it.',
    highlight: '4.50% p.a.',
    icon: Icons.trending_up,
    color: Color(0xFF43A047),
    features: [
      'Start from \$10 per month',
      'Automatic monthly transfer',
      'Withdraw anytime',
      'Track progress in the app',
    ],
  ),
  BankProduct(
    id: 'home-loan',
    name: 'Home Loan',
    category: 'Loans',
    shortDescription: 'Make your dream home real',
    description:
        'Finance a new house or condo with flexible repayment terms of '
        'up to 25 years.',
    highlight: 'From 7.5% p.a.',
    icon: Icons.house_outlined,
    color: Color(0xFF6D4C41),
    features: [
      'Up to 25-year term',
      'Finance up to 70% of property value',
      'Fast approval',
      'No early repayment fee after 3 years',
    ],
  ),
  BankProduct(
    id: 'personal-loan',
    name: 'Personal Loan',
    category: 'Loans',
    shortDescription: 'Cash for whatever you need',
    description:
        'A flexible loan for education, travel, a new phone or any '
        'personal need.',
    highlight: 'Up to \$20,000',
    icon: Icons.account_balance_wallet_outlined,
    color: Color(0xFFE53935),
    features: [
      'No collateral needed',
      'Terms from 6 to 60 months',
      'Fixed monthly payments',
      'Apply in 5 minutes',
    ],
  ),
];

// ---------------------------------------------------------------------------
// Small formatting helpers (no extra packages needed).

String formatMoney(double value, String currency) {
  final decimals = currency == 'KHR' ? 0 : 2;
  final parts = value.abs().toStringAsFixed(decimals).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final text = parts.length > 1 ? '$whole.${parts[1]}' : whole;
  return currency == 'KHR' ? '$text ៛' : '\$$text';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String formatDate(DateTime d) {
  final hour = d.hour.toString().padLeft(2, '0');
  final minute = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${_months[d.month - 1]} ${d.year}, $hour:$minute';
}

/// "13 DEC 2026"
String formatDayHeader(DateTime d) =>
    '${d.day} ${_months[d.month - 1].toUpperCase()} ${d.year}';

/// "2:21 PM"
String formatTime(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${d.hour < 12 ? 'AM' : 'PM'}';
}
