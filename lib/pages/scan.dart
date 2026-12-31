import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app.dart';
import '../data/api.dart';
import '../format.dart';
import '../ui/camera_view.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// The barcodes found on products.
const productFormats = [
  BarcodeFormat.ean13,
  BarcodeFormat.ean8,
  BarcodeFormat.upcA,
  BarcodeFormat.upcE,
];

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _isLooking = false;
  bool _isTyping = false;
  String? _message;
  Timer? _messageTimer;

  @override
  void dispose() {
    _messageTimer?.cancel();
    super.dispose();
  }

  void _say(String message) {
    if (!mounted) return;
    _messageTimer?.cancel();
    setState(() => _message = message);
    _messageTimer = Timer(const Duration(seconds: 4), () => setState(() => _message = null));
  }

  Future<void> _add(String code) async {
    final bag = context.bag;
    try {
      final product = await context.api.findProduct(code);
      bag.add(product);
      HapticFeedback.mediumImpact().ignore();
      SystemSound.play(SystemSoundType.click).ignore();
      _say('${product.name} added');
    } on ApiException catch (error) {
      if (error.status != 404) rethrow;
      throw const ApiException('This store does not know that barcode.', 404);
    }
  }

  Future<void> _onCode(String code) async {
    setState(() => _isLooking = true);
    try {
      await _add(code);
    } catch (error) {
      _say(errorText(error));
    } finally {
      if (mounted) setState(() => _isLooking = false);
    }
  }

  Future<void> _type() async {
    setState(() => _isTyping = true);
    await showCodeSheet(
      context,
      title: 'Type the barcode',
      label: 'Barcode number',
      hint: 'It is under the black lines.',
      action: 'Add to bag',
      keyboardType: TextInputType.number,
      onSubmit: _add,
    );
    if (mounted) setState(() => _isTyping = false);
  }

  @override
  Widget build(BuildContext context) {
    final bag = context.bag;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: camera,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: CameraView(
                  formats: productFormats,
                  frame: const Size(288, 160),
                  typeLabel: 'Type the barcode',
                  onType: _type,
                  onCode: _onCode,
                  isPaused: _isLooking || _isTyping,
                  isBusy: _isLooking,
                  message: _message,
                ),
              ),
              ColoredBox(
                color: context.colors.surface,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                  child: ListenableBuilder(
                    listenable: bag,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (bag.lastItem case final item?) ...[
                          BagRow(
                            name: item.product.name,
                            cents: item.product.cents,
                            quantity: item.quantity,
                            onChanged: (quantity) => bag.setQuantity(item.product, quantity),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (bag.count == 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'Hold a barcode inside the frame.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: context.colors.onSurfaceVariant),
                            ),
                          )
                        else
                          AppButton(
                            'View bag (${bag.count})',
                            trailing: money(bag.totalCents),
                            onPressed: () => context.go('/bag'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
