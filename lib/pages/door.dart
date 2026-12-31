import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app.dart';
import '../data/api.dart';
import '../format.dart';
import '../ui/camera_view.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

typedef _Verdict = ({bool isOk, String title, String text, String? detail});

/// Staff check exit passes here.
class DoorPage extends StatefulWidget {
  const DoorPage({super.key});

  @override
  State<DoorPage> createState() => _DoorPageState();
}

class _DoorPageState extends State<DoorPage> {
  _Verdict? _verdict;
  bool _isChecking = false;
  bool _isTyping = false;

  // Each pass works once, so a second check may only start after the first one has answered.
  Future<void> _check(String token) async {
    if (_isChecking) return;
    setState(() => _isChecking = true);
    _Verdict verdict;
    try {
      final exit = await context.api.checkExitPass(token);
      verdict = (
        isOk: true,
        title: 'Let them go',
        text: 'Paid',
        detail: '${things(exit.itemCount)}, ${money(exit.totalCents)}',
      );
      HapticFeedback.mediumImpact().ignore();
    } catch (error) {
      final (title, text) = _explain(error);
      verdict = (isOk: false, title: title, text: text, detail: null);
      HapticFeedback.heavyImpact().ignore();
    }
    if (!mounted) return;
    setState(() {
      _isChecking = false;
      _verdict = verdict;
    });
  }

  static (String, String) _explain(Object error) {
    final status = error is ApiException ? error.status : null;
    final reason = errorText(error);
    return switch (status) {
      409 when RegExp('used|verified').hasMatch(reason) => (
        'Pass already used',
        'Ask to see their receipt.',
      ),
      409 => ('Not paid', 'This order is not paid, or it was refunded.'),
      400 || 401 || 404 => ('Pass not valid', 'It may be old. Ask them to open it again.'),
      _ => ('Could not check', reason),
    };
  }

  Future<void> _type() async {
    setState(() => _isTyping = true);
    await showCodeSheet(
      context,
      title: 'Enter the code',
      label: 'Pass code',
      hint: 'For a handheld scanner, tap here and scan the pass.',
      action: 'Check pass',
      onSubmit: _check,
    );
    if (mounted) setState(() => _isTyping = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_verdict case final verdict?) {
      return _VerdictPage(verdict, onNext: () => setState(() => _verdict = null));
    }
    return AppPage(
      title: 'Door check',
      end: AppIconButton(
        LucideIcons.user,
        label: 'Account',
        onPressed: () => context.push('/account'),
      ),
      footer: Text(
        'Hold the shopper’s pass inside the frame.',
        textAlign: TextAlign.center,
        style: TextStyle(color: context.colors.onSurfaceVariant),
      ),
      child: CameraView(
        formats: const [BarcodeFormat.qrCode],
        frame: const Size.square(256),
        typeLabel: 'Enter the code',
        onType: _type,
        onCode: _check,
        isPaused: _isChecking || _isTyping,
        isBusy: _isChecking,
      ),
    );
  }
}

class _VerdictPage extends StatelessWidget {
  const _VerdictPage(this.verdict, {required this.onNext});

  final _Verdict verdict;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => AppPage(
    footer: AppButton(
      verdict.isOk ? 'Scan next pass' : 'Scan again',
      look: Look.dark,
      onPressed: onNext,
    ),
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Container(
                width: 168,
                height: 168,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: verdict.isOk ? lime : refuse,
                ),
                child: Icon(
                  verdict.isOk ? LucideIcons.check : LucideIcons.x,
                  size: 92,
                  color: verdict.isOk ? ink : Colors.white,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                verdict.title,
                style: context.text.displayMedium!.copyWith(fontSize: 36),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                verdict.text,
                style: context.text.bodyLarge!.copyWith(
                  fontSize: 18,
                  color: context.colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (verdict.detail case final detail?) ...[
                const SizedBox(height: 24),
                Text(detail, style: context.text.headlineSmall, textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
