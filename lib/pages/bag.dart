import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../format.dart';
import '../ui/brand.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class BagPage extends StatefulWidget {
  const BagPage({super.key});

  @override
  State<BagPage> createState() => _BagPageState();
}

class _BagPageState extends State<BagPage> {
  @override
  void initState() {
    super.initState();
    // After the first frame, because the bag tells other pages to build again.
    WidgetsBinding.instance.addPostFrameCallback((_) => context.bag.refresh().ignore());
  }

  @override
  Widget build(BuildContext context) {
    final bag = context.bag;
    return ListenableBuilder(
      listenable: bag,
      builder: (context, _) {
        if (bag.count == 0) {
          return AppPage(
            title: 'Bag',
            footer: AppButton('Scan', onPressed: () => context.go('/scan')),
            child: const Message(
              picture: Bip(size: 136),
              title: 'Nothing in here yet',
              text: 'Scan something to start.',
            ),
          );
        }
        return AppPage(
          title: 'Bag',
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bag.taxCents > 0) ...[
                SumLine(
                  'Tax',
                  money(bag.taxCents),
                  style: TextStyle(color: context.colors.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
              ],
              SumLine('Total', money(bag.totalCents), style: context.text.headlineSmall),
              const SizedBox(height: 14),
              if (bag.isOverLimit) ...[
                const ErrorNote('The store has fewer left. Take some out to pay.'),
                const SizedBox(height: 14),
              ],
              AppButton('Pay', onPressed: bag.isOverLimit ? null : () => context.push('/pay')),
            ],
          ),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: bag.items.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (_, index) {
              final item = bag.items[index];
              return Padding(
                key: ValueKey(item.product.id),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: BagRow(
                  item,
                  onChanged: (quantity) => bag.setQuantity(item.product, quantity),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
