import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../ui/theme.dart';

/// The main pages for shoppers, staff or admins, with their tabs along the bottom.
class TabsPage extends StatelessWidget {
  const TabsPage({super.key, required this.path, required this.child});

  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: child,
    bottomNavigationBar: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: ListenableBuilder(
            listenable: context.bag,
            builder: (context, _) {
              final count = context.bag.count;
              return Row(
                children: [
                  if (context.isAdmin) ...[
                    _tab(context, '/dashboard', LucideIcons.chartNoAxesColumn, 'Dashboard'),
                    _tab(context, '/orders', LucideIcons.receiptText, 'Orders'),
                    _tab(context, '/products', LucideIcons.package, 'Products'),
                    _tab(context, '/door', LucideIcons.scanQrCode, 'Door'),
                  ] else if (path == '/door' || path == '/products') ...[
                    _tab(context, '/door', LucideIcons.scanQrCode, 'Door check'),
                    _tab(context, '/products', LucideIcons.package, 'Products'),
                  ] else ...[
                    _tab(context, '/scan', LucideIcons.scanBarcode, 'Scan'),
                    _tab(
                      context,
                      '/bag',
                      LucideIcons.shoppingBag,
                      count == 0 ? 'Bag' : 'Bag ($count)',
                    ),
                    _tab(context, '/receipts', LucideIcons.receiptText, 'Receipts'),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    ),
  );

  Widget _tab(BuildContext context, String to, IconData icon, String label) {
    final isOn = to == path;
    final color = isOn ? context.colors.onSurface : context.colors.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        selected: isOn,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isOn ? null : () => context.go(to),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: context.text.labelSmall!.copyWith(
                    color: color,
                    fontWeight: isOn ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
