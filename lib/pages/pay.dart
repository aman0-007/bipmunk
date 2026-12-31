import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/api.dart';
import '../data/bag.dart';
import '../format.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class PayPage extends StatefulWidget {
  const PayPage({super.key});

  @override
  State<PayPage> createState() => _PayPageState();
}

class _PayPageState extends State<PayPage> {
  // The bag as it was when this page opened; paying empties it.
  late final _bag = context.bag;
  late final _count = _bag.count;
  late final _subtotal = _bag.subtotalCents;
  late final _tax = _bag.taxCents;
  late final _estimate = _bag.totalCents;

  /// Set when the store's total differs; the shopper must agree to it before paying.
  int? _storeTotal;
  String? _error;
  bool _isPaying = false;

  int get _total => _storeTotal ?? _estimate;

  Future<void> _pay() async {
    setState(() {
      _isPaying = true;
      _error = null;
    });
    try {
      final order = await _bag.pay(_total);
      if (mounted) context.go('/pass/${order.id}');
    } on TotalChangedException catch (change) {
      if (mounted) setState(() => _storeTotal = change.totalCents);
    } catch (error) {
      if (mounted) setState(() => _error = errorText(error));
    } finally {
      if (mounted) setState(() => _isPaying = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isPaying,
    child: AppPage(
      onBack: _isPaying ? () {} : () => context.canPop() ? context.pop() : context.go('/bag'),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error?) ...[ErrorNote(error), const SizedBox(height: 16)],
          AppButton(
            _isPaying ? 'Paying' : 'Pay ${money(_total)}',
            isBusy: _isPaying,
            onPressed: _count == 0 ? null : _pay,
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('To pay', style: TextStyle(color: context.colors.onSurfaceVariant)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(money(_total), style: context.text.displayLarge),
            ),
            if (_storeTotal != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  'The total changed from ${money(_estimate)}. Nothing has been charged. '
                  'Pay to accept the new total.',
                  style: context.text.titleMedium,
                ),
              ),
            ],
            const SizedBox(height: 32),
            if (_storeTotal case final storeTotal?)
              SumLine('${things(_count)} with tax', money(storeTotal))
            else ...[
              SumLine(things(_count), money(_subtotal)),
              const SizedBox(height: 14),
              SumLine('Tax', money(_tax)),
            ],
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.creditCard),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Test card', style: context.text.titleMedium),
                        Text(
                          'No real money moves yet',
                          style: context.text.bodySmall!.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
