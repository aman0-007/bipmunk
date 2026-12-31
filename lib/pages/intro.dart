import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../ui/brand.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Shows how it works when the app is opened for the first time.
class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  static const _steps = [
    (
      icon: LucideIcons.scanBarcode,
      mood: BipMood.listening,
      title: 'Scan as you shop',
      text: 'Point your phone at the barcode, then put it in your bag. You always see the total.',
    ),
    (
      icon: LucideIcons.smartphone,
      mood: BipMood.calm,
      title: 'Pay on your phone',
      text: 'Pay when you are done. There is no till and no queue.',
    ),
    (
      icon: LucideIcons.check,
      mood: BipMood.happy,
      title: 'Show your pass and go',
      text: 'Your exit pass is a QR code or a short sound. The door checks it and lets you out.',
    ),
  ];

  final _pages = PageController();
  int _step = 0;

  bool get _isLast => _step == _steps.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() {
    context.settings.finishIntro();
    context.go('/');
  }

  void _goTo(int step) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(step);
    } else {
      _pages.animateToPage(
        step,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == 0,
    onPopInvokedWithResult: (didPop, _) => didPop ? null : _goTo(_step - 1),
    child: AppPage(
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: 'Step ${_step + 1} of ${_steps.length}',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (var i = 0; i < _steps.length; i++) _dot(context, isOn: i == _step)],
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            _isLast ? 'Get started' : 'Next',
            onPressed: _isLast ? _finish : () => _goTo(_step + 1),
          ),
          const SizedBox(height: 6),
          // Keeps its place on the last step, so that the main button does not move.
          Visibility.maintain(
            visible: !_isLast,
            child: AppButton('Skip', look: Look.quiet, onPressed: _finish),
          ),
        ],
      ),
      child: PageView(
        controller: _pages,
        onPageChanged: (step) => setState(() => _step = step),
        children: [
          for (final step in _steps)
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(child: _picture(step.icon, step.mood)),
                    const SizedBox(height: 32),
                    Semantics(
                      header: true,
                      child: Text(step.title, style: context.text.headlineLarge),
                    ),
                    const SizedBox(height: 14),
                    Text(step.text, style: TextStyle(color: context.colors.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _picture(IconData icon, BipMood mood) => SizedBox(
    width: 208,
    height: 184,
    child: Stack(
      children: [
        Bip(size: 176, mood: mood),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: lime),
            child: Icon(icon, size: 36, color: ink),
          ),
        ),
      ],
    ),
  );

  Widget _dot(BuildContext context, {required bool isOn}) => Container(
    width: isOn ? 24 : 8,
    height: 8,
    margin: const EdgeInsets.symmetric(horizontal: 3),
    decoration: BoxDecoration(
      color: isOn ? context.colors.onSurface : context.colors.outlineVariant,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}
