import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/models.dart';
import '../format.dart';
import '../ui/store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

extension on OrderStatus {
  String get label => switch (this) {
    OrderStatus.pending => 'Not paid',
    OrderStatus.completed => 'Paid',
    OrderStatus.refunded => 'Refunded',
    OrderStatus.cancelled => 'Cancelled',
  };
}

/// Everyone's orders, for admins.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, this.status});

  /// The name of the status to show first. All orders when null.
  final String? status;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late OrderStatus? _status = OrderStatus.values.asNameMap()[widget.status];

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Orders',
    end: AppIconButton(
      LucideIcons.user,
      label: 'Account',
      onPressed: () => context.push('/account'),
    ),
    child: Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ChoiceRow<OrderStatus?>(
            value: _status,
            choices: {
              null: 'All',
              for (final status in const [
                OrderStatus.completed,
                OrderStatus.pending,
                OrderStatus.refunded,
                OrderStatus.cancelled,
              ])
                status: status.label,
            },
            onChanged: (status) => setState(() => _status = status),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: PagedList(
            query: _status,
            load: (page) => context.api.getAllOrders(status: _status, page: page),
            empty: const Message(title: 'No orders here'),
            builder: (_, order) => OrderRow(order),
          ),
        ),
      ],
    ),
  );
}

/// An order in a list, which opens its page.
class OrderRow extends StatelessWidget {
  const OrderRow(this.order, {super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final quiet = context.text.bodySmall!.copyWith(color: context.colors.onSurfaceVariant);
    return InkWell(
      onTap: () => context.push('/orders/${order.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: SizedBox(
          width: double.infinity,
          // The amount moves below the number when the text is large.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            runSpacing: 4,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.number, style: context.text.titleMedium),
                  Text('${dayAndTime(order.createdAt)}, ${things(order.itemCount)}', style: quiet),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(money(order.totalCents), style: context.text.titleMedium),
                  Text(order.status.label, style: quiet),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One order with everything in it, and a way to refund or cancel it.
class OrderPage extends StatelessWidget {
  const OrderPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Order',
    onBack: () => context.canPop() ? context.pop() : context.go('/orders'),
    child: Loader(
      load: () => context.api.getOrder(orderId),
      changes: context.api.storeChanges,
      builder: (context, order, reload) => Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: reload,
              color: ink,
              backgroundColor: lime,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                children: [
                  Text(
                    '${order.number}, ${order.status.label.toLowerCase()}',
                    style: TextStyle(color: context.colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    money(order.totalCents),
                    style: context.text.displayMedium!.copyWith(fontSize: 36),
                  ),
                  const SizedBox(height: 16),
                  for (final (label, date) in [
                    ('Made', order.createdAt),
                    ('Paid', order.paidAt),
                    ('Left the store', order.exitedAt),
                    ('Refunded', order.refundedAt),
                  ])
                    if (date != null) DetailLine(label, dayAndTime(date)),
                  const SizedBox(height: 24),
                  Text(things(order.itemCount), style: context.text.titleLarge),
                  const SizedBox(height: 8),
                  for (final item in order.items) ...[
                    SumLine(
                      item.name,
                      money(item.quantity * item.unitCents),
                      style: context.text.titleMedium,
                    ),
                    Text(
                      '${item.quantity} × ${money(item.unitCents)}',
                      style: context.text.bodySmall!.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Divider(),
                  const SizedBox(height: 12),
                  SumLine('Subtotal', money(order.subtotalCents)),
                  const SizedBox(height: 4),
                  SumLine('Tax', money(order.taxCents)),
                  const SizedBox(height: 4),
                  SumLine('Total', money(order.totalCents), style: context.text.titleMedium),
                ],
              ),
            ),
          ),
          if (order.status == OrderStatus.completed || order.status == OrderStatus.pending)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: order.status == OrderStatus.completed
                  ? AppButton(
                      'Refund',
                      look: Look.dark,
                      onPressed: () => showAppSheet<void>(
                        context,
                        title: 'Refund ${money(order.totalCents)}?',
                        child: _RefundForm(order),
                      ),
                    )
                  : AppButton(
                      'Cancel order',
                      look: Look.dark,
                      onPressed: () => showConfirm(
                        context,
                        title: 'Cancel ${order.number}?',
                        text:
                            'The shopper can no longer pay for it, and the things go back into '
                            'stock.',
                        action: 'Cancel order',
                        done: '${order.number} cancelled.',
                        onConfirm: () => context.api.cancelOrder(order.id),
                      ),
                    ),
            ),
        ],
      ),
    ),
  );
}

class _RefundForm extends StatefulWidget {
  const _RefundForm(this.order);

  final Order order;

  @override
  State<_RefundForm> createState() => _RefundFormState();
}

class _RefundFormState extends State<_RefundForm> {
  final _reason = TextEditingController();

  /// Things that already left the store usually do not come back.
  late bool _restock = widget.order.exitedAt == null;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _refund() async {
    await context.api.refundOrder(widget.order.id, reason: _reason.text.trim(), restock: _restock);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ActionForm(
    label: 'Refund',
    look: Look.dark,
    onSubmit: _refund,
    after: Padding(
      padding: const EdgeInsets.only(top: 6),
      child: AppButton('Go back', look: Look.quiet, onPressed: () => Navigator.pop(context)),
    ),
    children: (submit) => [
      Text(
        'The whole order is refunded and its exit pass stops working. This cannot be undone.',
        style: TextStyle(color: context.colors.onSurfaceVariant),
      ),
      AppField(
        label: 'Reason (optional)',
        controller: _reason,
        validator: (value) => value!.length > 255 ? 'Use at most 255 characters.' : null,
        onSubmitted: submit,
      ),
      AppSwitch(
        'Put the things back into stock',
        isOn: _restock,
        onChanged: (isOn) => setState(() => _restock = isOn),
      ),
    ],
  );
}
