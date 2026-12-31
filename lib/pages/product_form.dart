import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../ui/camera_view.dart';
import '../ui/product_picture.dart';
import '../ui/store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'scan.dart';

class AddProductPage extends StatelessWidget {
  const AddProductPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Add product',
    onBack: () => context.canPop() ? context.pop() : context.go('/products'),
    child: const _ProductForm(),
  );
}

class EditProductPage extends StatelessWidget {
  const EditProductPage({super.key, required this.barcode});

  final String barcode;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Edit product',
    onBack: () => context.canPop() ? context.pop() : context.go('/products'),
    child: Loader(
      load: () => context.api.getStockItem(barcode),
      builder: (_, item, _) => _ProductForm(item: item),
    ),
  );
}

/// Whole paise from what someone typed, or null when it is not a price.
int? parsePrice(String text) {
  final match = RegExp(r'^(\d{1,8})(?:\.(\d{1,2}))?$').firstMatch(text.trim());
  if (match == null) return null;
  return int.parse(match[1]!) * 100 + int.parse((match[2] ?? '').padRight(2, '0'));
}

/// Adds a product, or changes one when it is given.
class _ProductForm extends StatefulWidget {
  const _ProductForm({this.item});

  final StockItem? item;

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  late final _item = widget.item;
  final _barcode = TextEditingController();
  late final _name = TextEditingController(text: _item?.name);
  late final _category = TextEditingController(text: _item?.category);
  late final _price = TextEditingController(
    text: _item == null ? null : (_item.cents / 100).toStringAsFixed(2),
  );
  final _stock = TextEditingController();
  late bool _isActive = _item?.isActive ?? true;

  /// The name and category that the drawing shows. Follows the fields once the typing stops.
  late (String, String) _drawn = (_name.text, _category.text);
  Timer? _typing;

  @override
  void initState() {
    super.initState();
    _name.addListener(_onTyped);
    _category.addListener(_onTyped);
  }

  void _onTyped() {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () {
      setState(() => _drawn = (_name.text, _category.text));
    });
  }

  @override
  void dispose() {
    _typing?.cancel();
    for (final field in [_barcode, _name, _category, _price, _stock]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _scan() async {
    final code = await Navigator.of(
      context,
      rootNavigator: true,
    ).push<String>(MaterialPageRoute(builder: (_) => const _ScanCodePage()));
    if (code != null && mounted) _barcode.text = code;
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final category = _category.text.trim().isEmpty ? 'General' : _category.text.trim();
    final cents = parsePrice(_price.text)!;
    if (_item case final item?) {
      await context.api.saveProduct(
        item.id,
        name: name,
        category: category,
        cents: cents,
        isActive: _isActive,
      );
    } else {
      final api = context.api;
      final barcode = _barcode.text.trim();
      try {
        await api.addProduct(
          barcode: barcode,
          name: name,
          category: category,
          cents: cents,
          stock: int.parse(_stock.text.trim()),
        );
      } on ApiException catch (error) {
        if (error.status != 409) rethrow;
        final known = await api.getStockItem(barcode);
        if (known.isActive) rethrow;
        throw ApiException(
          'You removed ${known.name}, which has this barcode. Choose Also removed in the list, '
          'open it and put it back on sale.',
        );
      }
    }
    if (!mounted) return;
    showNote(context, '$name saved.');
    context.canPop() ? context.pop() : context.go('/products');
  }

  static String? _checkLength(String? value, int max, String empty) => switch (value!.trim()) {
    '' => empty,
    final text when text.length > max => 'Use at most $max characters.',
    _ => null,
  };

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
    child: ActionForm(
      label: _item == null ? 'Add product' : 'Save',
      onSubmit: _save,
      children: (submit) => [
        Center(child: ProductPicture.of(_drawn.$1, _drawn.$2, size: 120)),
        if (_item case final item?)
          Text(
            'Barcode ${item.barcode}',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.onSurfaceVariant),
          )
        else
          AppField(
            label: 'Barcode',
            controller: _barcode,
            keyboardType: TextInputType.number,
            validator: (value) => _checkLength(value, 255, 'Scan or type the barcode.'),
            end: AppIconButton(
              LucideIcons.scanBarcode,
              label: 'Scan the barcode',
              onPressed: _scan,
            ),
          ),
        AppField(
          label: 'Name',
          controller: _name,
          hint: 'With the size, such as Tata Salt 1 kg.',
          validator: (value) => _checkLength(value, 255, 'Enter the name.'),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppField(
              label: 'Category',
              controller: _category,
              validator: (value) =>
                  value!.trim().length > 100 ? 'Use at most 100 characters.' : null,
            ),
            const SizedBox(height: 10),
            ListenableBuilder(
              listenable: _category,
              builder: (_, _) => ChoiceRow(
                padding: EdgeInsets.zero,
                value: _category.text,
                choices: {for (final name in productCategories) name: name},
                onChanged: (name) => _category.text = name,
              ),
            ),
          ],
        ),
        AppField(
          label: 'Price (₹)',
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) => parsePrice(value!) == null ? 'Enter a price, such as 45.50.' : null,
          onSubmitted: _item == null ? null : submit,
        ),
        if (_item == null)
          AppField(
            label: 'How many in stock',
            controller: _stock,
            keyboardType: TextInputType.number,
            validator: (value) =>
                RegExp(r'^\d{1,9}$').hasMatch(value!.trim()) ? null : 'Enter a whole number.',
            onSubmitted: submit,
          )
        else
          AppSwitch(
            'On sale',
            text: 'When off, shoppers cannot buy it. Past receipts still show it.',
            isOn: _isActive,
            onChanged: (isOn) => setState(() => _isActive = isOn),
          ),
      ],
    ),
  );
}

/// Reads one barcode and goes back with it.
class _ScanCodePage extends StatefulWidget {
  const _ScanCodePage();

  @override
  State<_ScanCodePage> createState() => _ScanCodePageState();
}

class _ScanCodePageState extends State<_ScanCodePage> {
  bool _isDone = false;

  void _close([String? code]) {
    if (_isDone) return;
    setState(() => _isDone = true);
    Navigator.pop(context, code);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Scan the barcode',
    onBack: _close,
    child: CameraView(
      formats: productFormats,
      frame: const Size(288, 160),
      typeLabel: 'Type it instead',
      onType: _close,
      onCode: _close,
      isPaused: _isDone,
    ),
  );
}

/// Adds to or takes from the current stock, so sales made meanwhile are not overwritten.
Future<void> showStockSheet(BuildContext context, StockItem item) =>
    showAppSheet<void>(context, title: 'Change stock', child: _StockForm(item));

class _StockForm extends StatefulWidget {
  const _StockForm(this.item);

  final StockItem item;

  @override
  State<_StockForm> createState() => _StockFormState();
}

class _StockFormState extends State<_StockForm> {
  final _amount = TextEditingController();
  bool _isAdding = true;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = int.parse(_amount.text.trim());
    await context.api.changeStock(widget.item.id, _isAdding ? amount : -amount);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => ActionForm(
    label: 'Save',
    onSubmit: _save,
    children: (submit) => [
      Text(
        '${widget.item.name}, ${widget.item.stock} in stock',
        style: TextStyle(color: context.colors.onSurfaceVariant),
      ),
      ChoiceRow(
        padding: EdgeInsets.zero,
        value: _isAdding,
        choices: const {true: 'Add', false: 'Take away'},
        onChanged: (isAdding) => setState(() => _isAdding = isAdding),
      ),
      AppField(
        label: 'How many',
        controller: _amount,
        keyboardType: TextInputType.number,
        autofocus: true,
        validator: (value) => switch (int.tryParse(value!.trim())) {
          null || < 1 => 'Enter a whole number.',
          > 100000 => 'Use at most 100,000 at once.',
          final amount when !_isAdding && amount > widget.item.stock =>
            'There are only ${widget.item.stock}.',
          _ => null,
        },
        onSubmitted: submit,
      ),
    ],
  );
}
