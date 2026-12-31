import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/models.dart';
import '../format.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'orders.dart';
import 'products.dart';

/// How the store is doing, and the way to everything an admin can do.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Dashboard',
    end: AppIconButton(
      LucideIcons.user,
      label: 'Account',
      onPressed: () => context.push('/account'),
    ),
    child: Loader(
      load: context.api.getSummary,
      changes: context.api.storeChanges,
      builder: (context, summary, reload) => RefreshIndicator(
        onRefresh: reload,
        color: ink,
        backgroundColor: lime,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          children: [
            _Sales(summary),
            const SizedBox(height: 24),
            _Tiles([
              (summary.inStore, 'Paid today, still in store', '/orders?status=completed'),
              (summary.unpaid, 'Not paid yet', '/orders?status=pending'),
              (summary.refunded, 'Refunded this week', '/orders?status=refunded'),
              (summary.productCount, 'Products on sale', '/products'),
            ]),
            const SizedBox(height: 16),
            LinkRow(
              'Add product',
              icon: LucideIcons.packagePlus,
              leadsOn: true,
              onTap: () => context.push('/products/new'),
            ),
            LinkRow(
              'People',
              icon: LucideIcons.userCog,
              leadsOn: true,
              onTap: () => context.push('/people'),
            ),
            LinkRow(
              'Activity',
              icon: LucideIcons.history,
              leadsOn: true,
              onTap: () => context.push('/activity'),
            ),
            const SizedBox(height: 28),
            _Title('Running low', count: summary.low.length),
            if (summary.low.isEmpty)
              Text(
                'Everything is well stocked.',
                style: TextStyle(color: context.colors.onSurfaceVariant),
              )
            else
              _LowStock(summary.low),
            const SizedBox(height: 28),
            const _Title('Latest orders'),
            if (summary.latest.isEmpty)
              Text('No orders yet.', style: TextStyle(color: context.colors.onSurfaceVariant)),
            for (final order in summary.latest) OrderRow(order),
          ],
        ),
      ),
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.count = 0});

  final String text;
  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Semantics(
      header: true,
      child: Text(count == 0 ? text : '$text ($count)', style: context.text.titleLarge),
    ),
  );
}

/// The sales of one day in large, and a bar for each of the last seven days to choose from.
class _Sales extends StatefulWidget {
  const _Sales(this.summary);

  final StoreSummary summary;

  @override
  State<_Sales> createState() => _SalesState();
}

class _SalesState extends State<_Sales> {
  int _chosen = StoreSummary.dayCount - 1;

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final chosen = summary.days[_chosen];
    final quiet = TextStyle(color: context.colors.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sales, ${day(chosen.date).toLowerCaseStart()}', style: quiet),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(money(chosen.cents), style: context.text.displayMedium),
              ),
              Text('${chosen.orders} ${chosen.orders == 1 ? 'order' : 'orders'}', style: quiet),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _Bars(summary.days, chosen: _chosen, onChosen: (index) => setState(() => _chosen = index)),
        const SizedBox(height: 12),
        SumLine('Last 7 days', money(summary.weekCents), style: context.text.titleMedium),
        if (summary.isPartial)
          Text('Counted from the latest 1,000 orders.', style: quiet.copyWith(fontSize: 15)),
      ],
    );
  }
}

extension on String {
  /// "Today" in the middle of a line, while weekdays and months keep their capital.
  String toLowerCaseStart() => this == 'Today' || this == 'Yesterday' ? toLowerCase() : this;
}

class _Bars extends StatelessWidget {
  const _Bars(this.days, {required this.chosen, required this.onChosen});

  final List<DaySales> days;
  final int chosen;
  final ValueChanged<int> onChosen;

  static const _height = 112.0;

  @override
  Widget build(BuildContext context) {
    final top = days.fold(1, (most, day) => max(most, day.cents));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, sales) in days.indexed)
          Expanded(
            child: Semantics(
              button: true,
              selected: index == chosen,
              label: '${day(sales.date)}, ${money(sales.cents)}',
              excludeSemantics: true,
              onTap: () => onChosen(index),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChosen(index),
                child: Column(
                  children: [
                    SizedBox(
                      height: _height,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: sales.cents == 0 ? 0 : max(3, _height * sales.cents / top),
                          decoration: BoxDecoration(
                            color: index == chosen
                                ? context.colors.onSurface
                                : context.colors.outline,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ),
                      ),
                    ),
                    Container(height: 1, color: context.colors.outlineVariant),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat('EEE', 'en_US').format(sales.date),
                        style: context.text.labelSmall!.copyWith(
                          color: index == chosen
                              ? context.colors.onSurface
                              : context.colors.onSurfaceVariant,
                          fontWeight: index == chosen ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Numbers in two columns, or in one when the text is large.
class _Tiles extends StatelessWidget {
  const _Tiles(this.tiles);

  final List<(int, String, String)> tiles;

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.textScalerOf(context).scale(1) < 1.5 ? 2 : 1;
    return Column(
      spacing: 12,
      children: [
        for (var row = 0; row < tiles.length; row += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final (count, label, to) in tiles.skip(row).take(columns))
                  Expanded(
                    child: Material(
                      color: context.colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => context.go(to),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$count', style: context.text.headlineLarge),
                              Text(
                                label,
                                style: context.text.bodySmall!.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The emptiest products first, the rest after a tap.
class _LowStock extends StatefulWidget {
  const _LowStock(this.items);

  final List<StockItem> items;

  @override
  State<_LowStock> createState() => _LowStockState();
}

class _LowStockState extends State<_LowStock> {
  static const _few = 4;
  bool _showsAll = false;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final item in _showsAll ? widget.items : widget.items.take(_few)) ProductRow(item),
      if (!_showsAll && widget.items.length > _few)
        AppButton(
          'Show all ${widget.items.length}',
          look: Look.quiet,
          onPressed: () => setState(() => _showsAll = true),
        ),
    ],
  );
}
