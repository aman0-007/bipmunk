import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/code_gate.dart';
import 'theme.dart';
import 'widgets.dart';

/// The camera with a lime frame. Reports each new code once, and nothing while [isPaused].
class CameraView extends StatefulWidget {
  const CameraView({
    super.key,
    required this.formats,
    required this.frame,
    required this.typeLabel,
    required this.onType,
    required this.onCode,
    this.isPaused = false,
    this.isBusy = false,
    this.message,
  });

  final List<BarcodeFormat> formats;

  /// The size of the frame: wide for barcodes, square for QR codes.
  final Size frame;

  /// Opens the way to enter a code without the camera.
  final String typeLabel;
  final VoidCallback onType;
  final ValueChanged<String> onCode;
  final bool isPaused;
  final bool isBusy;

  /// A short note over the picture, such as what was added.
  final String? message;

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  late final _controller = MobileScannerController(
    formats: widget.formats,
    detectionTimeoutMs: 100,
    cameraResolution: const Size(1280, 720),
  );
  final _gate = CodeGate();

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty) return;
    if (_gate.isNew(code, DateTime.now()) && !widget.isPaused) widget.onCode(code);
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: camera,
    child: Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
          tapToFocus: true,
          placeholderBuilder: (_) => const ColoredBox(color: camera),
          errorBuilder: (_, _) => const ColoredBox(color: camera),
        ),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, state, _) => Stack(
            fit: StackFit.expand,
            children: [
              if (state.error case final error?)
                _CameraProblem(
                  isBlocked: error.errorCode == MobileScannerErrorCode.permissionDenied,
                  onRetry: () => _controller.start().ignore(),
                )
              else
                IgnorePointer(
                  child: Center(
                    child: Container(
                      constraints: BoxConstraints.loose(widget.frame),
                      margin: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        border: Border.all(color: lime, width: 3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: widget.isBusy || !state.isRunning
                          ? const Center(child: CircularProgressIndicator(color: Colors.white))
                          : null,
                    ),
                  ),
                ),
              if (state.torchState != TorchState.unavailable && state.isRunning)
                Positioned(
                  left: 12,
                  top: 12,
                  child: AppIconButton(
                    state.torchState == TorchState.on
                        ? LucideIcons.flashlightOff
                        : LucideIcons.flashlight,
                    label: state.torchState == TorchState.on
                        ? 'Turn the light off'
                        : 'Turn the light on',
                    color: Colors.white,
                    onPressed: () => _controller.toggleTorch().ignore(),
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          right: 12,
          top: 12,
          child: AppIconButton(
            LucideIcons.keyboard,
            label: widget.typeLabel,
            color: Colors.white,
            onPressed: widget.onType,
          ),
        ),
        if (widget.message case final message?)
          Positioned(
            left: 24,
            right: 24,
            bottom: 20,
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    message,
                    style: context.text.titleMedium!.copyWith(color: ink),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _CameraProblem extends StatelessWidget {
  const _CameraProblem({required this.isBlocked, required this.onRetry});

  final bool isBlocked;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 72, 32, 24),
      child: Column(
        children: [
          Text(
            isBlocked ? 'The camera is off' : 'The camera did not start',
            style: context.text.titleLarge!.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            isBlocked
                ? 'Allow the camera for this app in your phone settings, or type the code instead.'
                : 'Close other apps that use it, or type the code instead.',
            style: const TextStyle(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Try again',
              style: context.text.labelLarge!.copyWith(
                color: Colors.white,
                decoration: TextDecoration.underline,
                decorationColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Entering a code by hand. The sheet stays open with the reason when the code does not work.
Future<void> showCodeSheet(
  BuildContext context, {
  required String title,
  required String label,
  required String hint,
  required String action,
  TextInputType? keyboardType,
  required Future<void> Function(String code) onSubmit,
}) => showAppSheet<void>(
  context,
  title: title,
  child: _CodeForm(
    label: label,
    hint: hint,
    action: action,
    keyboardType: keyboardType,
    onSubmit: onSubmit,
  ),
);

class _CodeForm extends StatefulWidget {
  const _CodeForm({
    required this.label,
    required this.hint,
    required this.action,
    required this.keyboardType,
    required this.onSubmit,
  });

  final String label;
  final String hint;
  final String action;
  final TextInputType? keyboardType;
  final Future<void> Function(String code) onSubmit;

  @override
  State<_CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends State<_CodeForm> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ActionForm(
    label: widget.action,
    onSubmit: () async {
      await widget.onSubmit(_code.text.trim());
      if (context.mounted) Navigator.pop(context);
    },
    children: (submit) => [
      AppField(
        label: widget.label,
        hint: widget.hint,
        controller: _code,
        keyboardType: widget.keyboardType,
        autofocus: true,
        onSubmitted: submit,
      ),
    ],
  );
}
