import 'package:flutter/material.dart';

import 'mock_data.dart';

/// A savings goal like "New phone – $300".
class SavingsGoal {
  SavingsGoal({
    required this.name,
    required this.target,
    this.saved = 0,
    this.iconKey = 'phone',
    this.colorIndex = 0,
  });

  String name;
  double target;
  double saved;
  String iconKey;
  int colorIndex;

  double get progress => target <= 0 ? 0 : (saved / target).clamp(0, 1);
  bool get done => saved >= target;
  IconData get icon => goalIcons[iconKey] ?? Icons.savings;
  Color get color => goalColors[colorIndex % goalColors.length];
}

const goalIcons = <String, IconData>{
  'phone': Icons.phone_iphone,
  'laptop': Icons.laptop_mac,
  'travel': Icons.flight_takeoff,
  'bike': Icons.two_wheeler,
  'school': Icons.school,
  'gift': Icons.card_giftcard,
  'game': Icons.sports_esports,
  'home': Icons.home,
};

const goalColors = [
  Color(0xFF4FB8D6), // teal
  Color(0xFFB9A6FF), // purple
  Color(0xFF3BA776), // green
  Color(0xFFFFB547), // orange
  Color(0xFFE0524A), // red
];

final List<SavingsGoal> savingsGoals = [
  SavingsGoal(name: 'New phone', target: 300, saved: 120, iconKey: 'phone'),
  SavingsGoal(
      name: 'Trip to Kampot', target: 150, saved: 95, iconKey: 'travel', colorIndex: 2),
];

/// The "Cart": products the user wants to apply for, all at once.
final List<BankProduct> productBasket = [];
