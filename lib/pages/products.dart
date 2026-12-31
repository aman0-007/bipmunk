import 'dart:async';

import 'package:barcode_widget/barcode_widget.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/models.dart';
import '../format.dart';
import '../ui/product_picture.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Everything the store sells, for staff and admins.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _search = TextEditingController();
  Timer? _typing;

  List<StockItem>? _items;
  Object? _error;
  int _page = 0;
  bool _hasMore = true;
  bool _isLoading = false;

  /// Goes up with each new list, so that a late answer to an earlier search is dropped.
  int _list = 0;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    _isLoading = true;
    final list = _list;
    try {
      final (items, hasMore) = await context.api.getProducts(
        search: _search.text.trim(),
        page: _page + 1,
      );
      if (!mounted || list != _list) return;
      setState(() {
        _items = _page == 0 ? items : [..._items!, ...items];
        _page++;
        _hasMore = hasMore;
        _error = null;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || list != _list) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  /// Loads from the start while the old list stays on the screen.
  Future<void> _reload() {
    _typing?.cancel();
    _list++;
    _page = 0;
    _hasMore = true;
    _isLoading = false;
    return _loadMore();
  }

  void _retry() {
    setState(() => _error = null);
    _loadMore();
  }

  void _onTyped() {
    setState(() {}); // Shows or hides the button that clears the field.
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), _reload);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Products',
    end: AppIconButton(
      LucideIcons.user,
      label: 'Account',
      onPressed: () => context.push('/account'),
    ),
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
        Expanded(child: _content(context)),
      ],
    ),
  );

  Widget _content(BuildContext context) {
    final items = _items;
    if (_error case final error? when items == null || _page == 0) {
      return LoadFailed(error, onRetry: _retry);
    }
    if (items == null) return const Loading();
    if (items.isEmpty) {
      return _search.text.trim().isEmpty
          ? const Message(title: 'No products yet', text: 'An admin adds them on the website.')
          : const Message(title: 'No match', text: 'Try another name or barcode.');
    }
    return RefreshIndicator(
      onRefresh: _reload,
      color: ink,
      backgroundColor: lime,
      child: ListView.separated(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        itemCount: items.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(),
        itemBuilder: (_, index) {
          if (index < items.length) return _ProductRow(items[index]);
          if (_error case final error?) {
            return SizedBox(height: 240, child: LoadFailed(error, onRetry: _retry));
          }
          // The end of the list is on the screen, so the next page is needed.
          WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
          return const Padding(padding: EdgeInsets.all(24), child: Loading());
        },
      ),
    );
  }
}

String _stock(StockItem item) => item.stock == 0 ? 'None left' : '${item.stock} left';

class _ProductRow extends StatelessWidget {
  const _ProductRow(this.item);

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
                  Text(item.isActive ? item.barcode : '${item.barcode}, off sale', style: quiet),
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
      builder: (context, item, reload) => RefreshIndicator(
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
            _Detail('Category', item.category),
            _Detail('In stock', _stock(item), color: item.isLow ? context.colors.error : null),
            _Detail('On sale', item.isActive ? 'Yes' : 'No'),
            _Detail('Last change', dayAndTime(item.updatedAt)),
          ],
        ),
      ),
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

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: context.colors.onSurfaceVariant)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.text.titleMedium!.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
