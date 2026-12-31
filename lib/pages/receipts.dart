import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/models.dart';
import '../format.dart';
import '../ui/brand.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class ReceiptsPage extends StatelessWidget {
  const ReceiptsPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Receipts',
    end: AppIconButton(
      LucideIcons.user,
      label: 'Account',
      onPressed: () => context.push('/account'),
    ),
    child: Loader(
      load: context.api.getReceipts,
      builder: (context, receipts, reload) => receipts.isEmpty
          ? const Message(title: 'No receipts yet', text: 'They show up here after you pay.')
          : RefreshIndicator(
              onRefresh: reload,
              color: ink,
              backgroundColor: lime,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                itemCount: receipts.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, index) => _ReceiptRow(receipts[index]),
              ),
            ),
    ),
  );
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push(order.isPassDue ? '/pass/${order.id}' : '/receipts/${order.id}'),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SizedBox(
        width: double.infinity,
        // The amount moves below the date when the text is large.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day(order.paidAt!), style: context.text.titleMedium),
                Text(
                  things(order.itemCount) +
                      (order.status == OrderStatus.refunded ? ', refunded' : ''),
                  style: context.text.bodySmall!.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ],
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                if (order.isPassDue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: lime, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      'Show pass',
                      style: context.text.titleMedium!.copyWith(color: ink, fontSize: 14),
                    ),
                  ),
                Text(money(order.totalCents), style: context.text.titleMedium),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Receipt',
    end: const Padding(padding: EdgeInsets.only(right: 12), child: AppIcon(size: 40)),
    onBack: () => context.canPop() ? context.pop() : context.go('/receipts'),
    child: Loader(
      load: () => context.api.getOrder(orderId),
      builder: (context, order, _) => Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // Bip as a watermark, faint enough to read over.
                const Positioned.fill(
                  child: IgnorePointer(
                    child: Center(child: Opacity(opacity: 0.1, child: Bip(size: 280))),
                  ),
                ),
                _details(context, order),
              ],
            ),
          ),
          if (order.canShowPass)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: AppButton('Show exit pass', onPressed: () => context.push('/pass/$orderId')),
            ),
        ],
      ),
    ),
  );

  Widget _details(BuildContext context, Order order) {
    final quiet = TextStyle(color: context.colors.onSurfaceVariant);
    final small = context.text.bodySmall!.merge(quiet);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        for (final item in order.items) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: context.text.titleMedium),
                      Text('${item.quantity} × ${money(item.unitCents)}', style: small),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Text(money(item.quantity * item.unitCents)),
              ],
            ),
          ),
          const Divider(),
        ],
        const SizedBox(height: 20),
        SumLine('Subtotal', money(order.subtotalCents), style: quiet),
        const SizedBox(height: 8),
        SumLine('Tax', money(order.taxCents), style: quiet),
        const SizedBox(height: 8),
        SumLine('Total', money(order.totalCents), style: context.text.headlineSmall),
        const SizedBox(height: 24),
        SumLine('Order', order.number, style: small),
        for (final (label, date) in [
          ('Paid', order.paidAt),
          ('Left the store', order.exitedAt),
          ('Refunded', order.refundedAt),
        ])
          if (date != null) ...[
            const SizedBox(height: 8),
            SumLine(label, dayAndTime(date), style: small),
          ],
      ],
    );
  }
}
