import 'dart:async';

import 'package:barcode_widget/barcode_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/models.dart';
import '../format.dart';
import '../ui/product_picture.dart';
import '../ui/store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'product_form.dart';

/// Everything the store sells, for staff and admins.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _search = TextEditingController();
  Timer? _typing;

  /// What the list shows. Follows the field once the typing stops.
  String _query = '';

  /// Whether the list also has the products that were removed.
  bool _withOffSale = false;

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onTyped() {
    setState(() {}); // Shows or hides the button that clears the field.
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () {
      setState(() => _query = _search.text.trim());
    });
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Products',
    end: AppIconButton(
      LucideIcons.user,
      label: 'Account',
      onPressed: () => context.push('/account'),
    ),
    footer: context.isAdmin
        ? AppButton('Add product', onPressed: () => context.push('/products/new'))
        : null,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Semantics(
            label: 'Search products',
            child: TextField(
              controller: _search,
              onChanged: (_) => _onTyped(),
              textInputAction: TextInputAction.search,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: 'Name, barcode or category',
                hintStyle: TextStyle(color: context.colors.onSurfaceVariant),
                prefixIcon: Icon(LucideIcons.search, color: context.colors.onSurfaceVariant),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : AppIconButton(
                        LucideIcons.x,
                        label: 'Clear search',
                        onPressed: () {
                          _search.clear();
                          _onTyped();
                        },
                      ),
              ),
            ),
          ),
        ),
        if (context.isAdmin)
          Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(bottom: 8),
            child: ChoiceRow(
              value: _withOffSale,
              choices: const {false: 'On sale', true: 'Also removed'},
              onChanged: (withOffSale) => setState(() => _withOffSale = withOffSale),
            ),
          ),
        Expanded(
          child: PagedList(
            query: (_query, _withOffSale),
            load: (page) =>
                context.api.getProducts(search: _query, withOffSale: _withOffSale, page: page),
            empty: _query.isEmpty
                ? const Message(title: 'No products yet', text: 'An admin can add them.')
                : const Message(title: 'No match', text: 'Try another name or barcode.'),
            builder: (_, item) => ProductRow(item),
          ),
        ),
      ],
    ),
  );
}

String _stock(StockItem item) => item.stock == 0 ? 'None left' : '${item.stock} left';

/// A product in a list, which opens its page.
class ProductRow extends StatelessWidget {
  const ProductRow(this.item, {super.key});

  final StockItem item;

  @override
  Widget build(BuildContext context) {
    final quiet = context.text.bodySmall!.copyWith(color: context.colors.onSurfaceVariant);
    return InkWell(
      onTap: () => context.push('/products/${Uri.encodeComponent(item.barcode)}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            ProductPicture(item, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  Text(item.isActive ? item.barcode : '${item.barcode}, removed', style: quiet),
                  const SizedBox(height: 2),
                  // The stock moves below the price when the text is large.
                  Wrap(
                    spacing: 12,
                    children: [
                      Text(money(item.cents), style: context.text.titleMedium),
                      Text(
                        _stock(item),
                        style: item.isLow
                            ? quiet.copyWith(
                                color: context.colors.error,
                                fontWeight: FontWeight.w700,
                              )
                            : quiet,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(LucideIcons.chevronRight, size: 20, color: context.colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// All the details of one product, with a barcode that can be scanned from the screen.
class ProductPage extends StatelessWidget {
  const ProductPage({super.key, required this.barcode});

  final String barcode;

  @override
  Widget build(BuildContext context) => AppPage(
    onBack: () => context.canPop() ? context.pop() : context.go('/products'),
    child: Loader(
      load: () => context.api.getStockItem(barcode),
      changes: context.api.storeChanges,
      builder: (context, item, reload) => Column(
        children: [
          Expanded(child: _details(context, item, reload)),
          if (context.isAdmin)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              child: AppButton('Change stock', onPressed: () => showStockSheet(context, item)),
            ),
        ],
      ),
    ),
  );

  Future<void> _remove(BuildContext context, StockItem item) async {
    var isRemoved = false;
    await showConfirm(
      context,
      title: 'Remove ${item.name}?',
      text:
          'Shoppers can no longer buy it. Past receipts still show it. To put it back on sale '
          'later, choose Also removed in the list.',
      action: 'Remove product',
      done: '${item.name} removed.',
      onConfirm: () async {
        await context.api.removeProduct(item.id);
        isRemoved = true;
      },
    );
    if (isRemoved && context.mounted) context.canPop() ? context.pop() : context.go('/products');
  }

  Widget _details(BuildContext context, StockItem item, Future<void> Function() reload) =>
      RefreshIndicator(
        onRefresh: reload,
        color: ink,
        backgroundColor: lime,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Center(child: ProductPicture(item, size: 240)),
            const SizedBox(height: 24),
            Semantics(header: true, child: Text(item.name, style: context.text.headlineSmall)),
            const SizedBox(height: 4),
            Text(money(item.cents), style: context.text.headlineLarge),
            const SizedBox(height: 24),
            _Bars(item.barcode),
            const SizedBox(height: 16),
            DetailLine('Category', item.category),
            DetailLine('In stock', _stock(item), color: item.isLow ? context.colors.error : null),
            DetailLine('On sale', item.isActive ? 'Yes' : 'No'),
            DetailLine('Last change', dayAndTime(item.updatedAt)),
            if (context.isAdmin) ...[
              LinkRow(
                'Edit details',
                icon: LucideIcons.pencil,
                leadsOn: true,
                onTap: () => context.push('/products/${Uri.encodeComponent(barcode)}/edit'),
              ),
              if (item.isActive)
                LinkRow(
                  'Remove product',
                  icon: LucideIcons.trash2,
                  color: context.colors.error,
                  onTap: () => _remove(context, item),
                )
              else
                LinkRow(
                  'Put back on sale',
                  icon: LucideIcons.undo2,
                  onTap: () => showConfirm(
                    context,
                    title: 'Put ${item.name} back on sale?',
                    text: 'Shoppers can buy it again.',
                    action: 'Put back on sale',
                    done: '${item.name} is on sale again.',
                    onConfirm: () => context.api.saveProduct(
                      item.id,
                      name: item.name,
                      category: item.category,
                      cents: item.cents,
                      isActive: true,
                    ),
                  ),
                ),
            ],
          ],
        ),
      );
}

/// The barcode as printed on the pack, always dark on white so that scanners can read it.
class _Bars extends StatelessWidget {
  const _Bars(this.number);

  final String number;

  /// The kind that is on the pack, or one that can hold any text.
  static Barcode _kindOf(String number) => [
    Barcode.ean13(),
    Barcode.ean8(),
    Barcode.upcA(),
  ].firstWhere((kind) => kind.isValid(number), orElse: Barcode.code128);

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Barcode $number',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Column(
        children: [
          BarcodeWidget(
            barcode: _kindOf(number),
            data: number,
            height: 88,
            color: Colors.black,
            drawText: false,
            errorBuilder: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 10),
          SelectableText(
            number,
            textAlign: TextAlign.center,
            style: context.text.titleMedium!.copyWith(color: ink, letterSpacing: 2),
          ),
        ],
      ),
    ),
  );
}
