import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/extras_data.dart';
import '../data/mock_data.dart';
import '../data/storage.dart';
import '../l10n/strings.dart';
import '../services/notifier.dart';
import '../theme.dart';
import '../widgets/celebration.dart';

/// Savings goals: each goal has a ring that fills up as you add money.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  bool _celebrate = false;

  Account get _usd => accounts.firstWhere((a) => a.currency == 'USD',
      orElse: () => accounts.first);

  Future<void> _addMoney(SavingsGoal goal) async {
    final amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AmountSheet(goal: goal, available: _usd.balance),
    );
    if (amount == null || !mounted) return;

    final wasDone = goal.done;
    setState(() {
      goal.saved += amount;
      _usd.balance -= amount;
      recentTransactions.insert(
        0,
        Transaction(
          title: 'Saved to goal',
          counterparty: goal.name,
          subtitle: 'Savings goals',
          amount: -amount,
          currency: 'USD',
          date: DateTime.now(),
          icon: Icons.savings,
        ),
      );
    });
    HapticFeedback.mediumImpact();
    AppStorage.saveAll();

    if (!wasDone && goal.done) {
      // Goal reached: confetti + notification!
      setState(() => _celebrate = true);
      Notifier.show(
        context.tr('Goal reached! 🎉'),
        context.tr('You saved {amount} for {goal}.', {
          'amount': formatMoney(goal.target, 'USD'),
          'goal': goal.name,
        }),
      );
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _celebrate = false);
      });
    }
  }

  Future<void> _newGoal() async {
    final goal = await showModalBottomSheet<SavingsGoal>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _NewGoalSheet(),
    );
    if (goal == null) return;
    setState(() => savingsGoals.add(goal));
    AppStorage.saveAll();
  }

  void _delete(SavingsGoal goal) {
    setState(() {
      // Money saved in the goal goes back to the account.
      _usd.balance += goal.saved;
      savingsGoals.remove(goal);
    });
    AppStorage.saveAll();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AbaPalette.of(context);
    final total = savingsGoals.fold<double>(0, (s, g) => s + g.saved);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: palette.background,
          appBar: AppBar(
            backgroundColor: palette.background,
            title: Text(context.tr('Savings goals')),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.teal,
            foregroundColor: AppColors.navyDark,
            onPressed: _newGoal,
            icon: const Icon(Icons.add),
            label: Text(context.tr('New goal')),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.tealDark, AppColors.navi],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.savings, color: Colors.white, size: 40),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('Total saved'),
                              style: const TextStyle(color: Colors.white70)),
                          CountUpText(
                            value: total,
                            format: (v) => formatMoney(v, 'USD'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (savingsGoals.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    context.tr('No goals yet. Tap "New goal" to start saving!'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.subtext),
                  ),
                ),
              for (final goal in savingsGoals)
                Dismissible(
                  key: ObjectKey(goal),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _delete(goal),
                  child: _GoalCard(
                    goal: goal,
                    palette: palette,
                    onAdd: () => _addMoney(goal),
                  ),
                ),
            ],
          ),
        ),
        if (_celebrate) const Positioned.fill(child: ConfettiBurst(count: 120)),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.palette,
    required this.onAdd,
  });

  final SavingsGoal goal;
  final AbaPalette palette;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.tile,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          // Progress ring that animates to the new value.
          TweenAnimationBuilder<double>(
            tween: Tween(end: goal.progress),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, p, _) => SizedBox(
              width: 72,
              height: 72,
              child: CustomPaint(
                painter: _RingPainter(p, goal.color, palette.divider),
                child: Center(
                  child: goal.done
                      ? Icon(Icons.check, color: goal.color, size: 30)
                      : Icon(goal.icon, color: goal.color, size: 28),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(goal.name),
                  style: TextStyle(
                    color: palette.text,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatMoney(goal.saved, 'USD')} / ${formatMoney(goal.target, 'USD')}',
                  style: TextStyle(color: palette.subtext),
                ),
                const SizedBox(height: 2),
                Text(
                  goal.done
                      ? context.tr('Goal reached! 🎉')
                      : '${(goal.progress * 100).round()}%',
                  style: TextStyle(
                    color: goal.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: goal.done ? null : onAdd,
            icon: const Icon(Icons.add),
            tooltip: context.tr('Add money'),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.color, this.track);

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = size.width * 0.1;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(
      r,
      0,
      2 * pi,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      r,
      -pi / 2,
      2 * pi * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({required this.goal, required this.available});

  final SavingsGoal goal;
  final double available;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_controller.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = context.tr('Enter an amount'));
    } else if (amount > widget.available) {
      setState(() => _error = context.tr('Not enough money'));
    } else {
      Navigator.of(context).pop(amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.goal.target - widget.goal.saved;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Add money to {goal}', {'goal': context.tr(widget.goal.name)}),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              prefixText: '\$ ',
              labelText: context.tr('Amount'),
              errorText: _error,
              helperText:
                  '${context.tr('Available')}: ${formatMoney(widget.available, 'USD')}',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final v in [5.0, 10.0, 20.0, left])
                if (v > 0)
                  ActionChip(
                    label: Text(v == left
                        ? context.tr('Finish it ({amount})',
                            {'amount': formatMoney(left, 'USD')})
                        : formatMoney(v, 'USD')),
                    onPressed: () => _controller.text = v.toStringAsFixed(2),
                  ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: Text(context.tr('Save'))),
        ],
      ),
    );
  }
}

class _NewGoalSheet extends StatefulWidget {
  const _NewGoalSheet();

  @override
  State<_NewGoalSheet> createState() => _NewGoalSheetState();
}

class _NewGoalSheetState extends State<_NewGoalSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  String _icon = 'phone';
  int _color = 0;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.tr('New goal'),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: context.tr('Goal name')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: context.tr('Target amount'),
              prefixText: '\$ ',
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in goalIcons.entries)
                ChoiceChip(
                  label: Icon(e.value, size: 20),
                  selected: _icon == e.key,
                  onSelected: (_) => setState(() => _icon = e.key),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < goalColors.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _color = i),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: goalColors[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == i ? Colors.white : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              final target = double.tryParse(_target.text.trim());
              if (_name.text.trim().isEmpty || target == null || target <= 0) {
                return;
              }
              Navigator.of(context).pop(SavingsGoal(
                name: _name.text.trim(),
                target: target,
                iconKey: _icon,
                colorIndex: _color,
              ));
            },
            child: Text(context.tr('Create goal')),
          ),
        ],
      ),
    );
  }
}
