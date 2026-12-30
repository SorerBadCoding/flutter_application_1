import 'package:flutter/material.dart';

import 'mock_data.dart';

/// Extra fake data for the service screens (bills, cards, merchants, ...).

// ---------------------------------------------------------------------------
// Bills

class Biller {
  final String name;
  final IconData icon;
  final Color color;
  final String fieldLabel; // what the customer types: ID, phone, ...
  final List<double> quickAmounts;

  const Biller(
    this.name,
    this.icon,
    this.color, {
    this.fieldLabel = 'Customer ID',
    this.quickAmounts = const [],
  });
}

const billerGroups = <String, List<Biller>>{
  'Utilities': [
    Biller('EDC Electricity', Icons.bolt, Color(0xFFF9A825)),
    Biller('PPWSA Water', Icons.water_drop, Color(0xFF00ACC1)),
  ],
  'Phone & Internet': [
    Biller('Smart top-up', Icons.phone_android, Color(0xFF43A047),
        fieldLabel: 'Phone number', quickAmounts: [1, 2, 5, 10]),
    Biller('Cellcard top-up', Icons.phone_android, Color(0xFFF57C00),
        fieldLabel: 'Phone number', quickAmounts: [1, 2, 5, 10]),
    Biller('Metfone top-up', Icons.phone_android, Color(0xFFE53935),
        fieldLabel: 'Phone number', quickAmounts: [1, 2, 5, 10]),
    Biller('Home Internet', Icons.wifi, Color(0xFF1E88E5)),
  ],
  'Education & Insurance': [
    Biller('School fees', Icons.school, Color(0xFF8E24AA),
        fieldLabel: 'Student ID'),
    Biller('Insurance', Icons.health_and_safety, Color(0xFF00897B),
        fieldLabel: 'Policy number'),
  ],
};

const governmentBillers = [
  Biller('Tax (GDT)', Icons.receipt_long, Color(0xFF1565C0),
      fieldLabel: 'Tax ID'),
  Biller('NSSF', Icons.shield, Color(0xFF2E7D32), fieldLabel: 'NSSF ID'),
  Biller('Traffic fines', Icons.traffic, Color(0xFFE53935),
      fieldLabel: 'Ticket number'),
  Biller('Passport fees', Icons.badge, Color(0xFF6D4C41),
      fieldLabel: 'Application number'),
  Biller('Customs (GDCE)', Icons.local_shipping, Color(0xFF546E7A),
      fieldLabel: 'Declaration number'),
];

/// Finds a biller by name in any list.
Biller? findBiller(String name) {
  for (final b in [...billerGroups.values.expand((list) => list), ...governmentBillers]) {
    if (b.name == name) return b;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Merchants (ABA Merchants + ABA Scan)

class Merchant {
  final String name;
  final String category;
  final IconData icon;
  final Color color;
  final String? deal;

  const Merchant(this.name, this.category, this.icon, this.color, {this.deal});
}

const merchants = [
  Merchant('Bean Coffee', 'Cafe', Icons.local_cafe, Color(0xFF6D4C41),
      deal: '10% off with Scan QR'),
  Merchant('Fresh Mart', 'Supermarket', Icons.shopping_cart, Color(0xFFE53935)),
  Merchant('City Mall', 'Shopping', Icons.store, Color(0xFF1E88E5),
      deal: '5% cashback'),
  Merchant('Khmer Kitchen', 'Restaurant', Icons.restaurant, Color(0xFFFB8C00)),
  Merchant('Go Fuel Station', 'Fuel', Icons.local_gas_station, Color(0xFFD32F2F),
      deal: '\$1 off'),
  Merchant('Pharmacy Plus', 'Health', Icons.local_pharmacy, Color(0xFF43A047)),
];

// ---------------------------------------------------------------------------
// Favorites (saved payment templates)

class PaymentTemplate {
  final String name;
  final String recipient; // person name or biller name
  final double amount;
  final IconData icon;
  final bool isBill;

  const PaymentTemplate({
    required this.name,
    required this.recipient,
    required this.amount,
    required this.icon,
    this.isBill = false,
  });
}

final List<PaymentTemplate> paymentTemplates = [
  const PaymentTemplate(
    name: 'Lunch money',
    recipient: 'Vanna Chea',
    amount: 10,
    icon: Icons.swap_horiz,
  ),
  const PaymentTemplate(
    name: 'Phone top-up',
    recipient: 'Smart top-up',
    amount: 5,
    icon: Icons.phone_android,
    isBill: true,
  ),
  const PaymentTemplate(
    name: 'Electricity',
    recipient: 'EDC Electricity',
    amount: 30,
    icon: Icons.bolt,
    isBill: true,
  ),
];

// ---------------------------------------------------------------------------
// Cards

class BankCard {
  final String name;
  final String last4;
  final String expiry;
  final String network;
  final List<Color> colors;
  bool locked;
  bool onlinePayments;
  double dailyLimit;

  BankCard({
    required this.name,
    required this.last4,
    required this.expiry,
    required this.network,
    required this.colors,
    this.locked = false,
    this.onlinePayments = true,
    this.dailyLimit = 1000,
  });
}

final List<BankCard> bankCards = [
  BankCard(
    name: 'Visa Classic Debit',
    last4: '1234',
    expiry: '09/29',
    network: 'VISA',
    colors: const [Color(0xFF1B6E92), Color(0xFF0C1A26)],
  ),
  BankCard(
    name: 'Mastercard Platinum',
    last4: '8842',
    expiry: '12/28',
    network: 'mastercard',
    colors: const [Color(0xFF4A4A4A), Color(0xFF000000)],
    dailyLimit: 3000,
  ),
];

// ---------------------------------------------------------------------------
// Auto payments

class AutoPayment {
  final String name;
  final double amount;
  final int dayOfMonth;
  final IconData icon;
  bool enabled;

  AutoPayment(this.name, this.amount, this.dayOfMonth, this.icon,
      {this.enabled = true});
}

final List<AutoPayment> autoPayments = [
  AutoPayment('Home Internet', 25, 5, Icons.wifi),
  AutoPayment('Savings plan', 50, 1, Icons.savings),
  AutoPayment('Gym membership', 20, 15, Icons.fitness_center, enabled: false),
];

// ---------------------------------------------------------------------------
// Exchange rates (KHR for 1 unit). Demo numbers, not live rates.

const exchangeRates = <String, (double buy, double sell)>{
  'USD': (4085.0, 4105.0),
  'EUR': (4380.0, 4520.0),
  'THB': (118.0, 124.0),
  'CNY': (560.0, 580.0),
  'JPY': (26.5, 28.0),
};

/// Converts [amount] of [from] currency into [to] currency using the
/// bank's buy rate for the money coming in and sell rate for going out.
double convertCurrency(double amount, String from, String to) {
  if (from == to) return amount;
  final inRiel = from == 'KHR' ? amount : amount * exchangeRates[from]!.$1;
  return to == 'KHR' ? inRiel : inRiel / exchangeRates[to]!.$2;
}

// ---------------------------------------------------------------------------
// Spending analytics

const spendingCategories = [
  ('Food & drinks', 86.5, Icons.restaurant, Color(0xFFFB8C00)),
  ('Bills', 57.8, Icons.receipt_long, Color(0xFF1E88E5)),
  ('Transfers', 40.0, Icons.swap_horiz, Color(0xFF4FB8D6)),
  ('Shopping', 32.0, Icons.shopping_bag, Color(0xFF8E24AA)),
  ('Transport', 12.5, Icons.directions_car, Color(0xFF43A047)),
];

// ---------------------------------------------------------------------------
// Mini apps: what each one does

const miniAppInfo = <String, String>{
  'NSSF': 'Pay your NSSF contributions in a few taps.',
  'Fast Express': 'Send and track parcels across Cambodia.',
  'Tax (GDT)': 'Pay taxes to the General Department of Taxation.',
  'E-Visa': 'Apply for a Cambodian visa online.',
  'EDC Bills': 'Pay your electricity bill anytime.',
  'Water Bills': 'Pay your water bill anytime.',
};

/// Mini apps that can pay a biller.
const miniAppBiller = <String, String>{
  'NSSF': 'NSSF',
  'Tax (GDT)': 'Tax (GDT)',
  'EDC Bills': 'EDC Electricity',
  'Water Bills': 'PPWSA Water',
};

// ---------------------------------------------------------------------------
// Home screen customization

/// The 6 big tiles, in the order the user chose.
final List<ServiceItem> homeTiles = List.of(favoriteServices);

/// Which home sections are shown.
final Map<String, bool> homeSections = {
  'Notifications & promotions': true,
  'Mini apps': true,
  'Discover new': true,
  'Frequent payments': true,
  'Spending analytics': true,
};

/// Wallpapers for the top of the home screen (dark mode).
/// Index 0 = the normal ABA look.
const wallpapers = <List<Color>>[
  [Color(0xFF0C1A26), Color(0xFF243B50)],
  [Color(0xFF1D2B64), Color(0xFF3A1F5C)],
  [Color(0xFF0F3D3E), Color(0xFF1B6E5A)],
  [Color(0xFF3E1F1F), Color(0xFF7A2E2E)],
  [Color(0xFF1A1A1A), Color(0xFF3A3A3A)],
  [Color(0xFF2B1B3D), Color(0xFF8C4A2F)],
];
int homeWallpaper = 0;

const referralCode = 'SOKDARA26';
