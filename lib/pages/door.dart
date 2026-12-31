import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app.dart';
import '../data/sound.dart';
import '../data/verdict.dart';
import '../ui/camera_view.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'door_sound.dart';

/// Staff check exit passes here.
class DoorPage extends StatefulWidget {
  const DoorPage({super.key});

  @override
  State<DoorPage> createState() => _DoorPageState();
}

class _DoorPageState extends State<DoorPage> {
  Verdict? _verdict;
  bool _isChecking = false;

  /// While a sheet for typing or listening is open.
  bool _isAway = false;

  // Each pass works once, so a second check may only start after the first one has answered.
  Future<void> _check(String token) async {
    if (_isChecking) return;
    setState(() => _isChecking = true);
    final verdict = await verdictOf(context.api.checkExitPass(token));
    (verdict.isOk ? HapticFeedback.mediumImpact() : HapticFeedback.heavyImpact()).ignore();
    if (!mounted) return;
    setState(() {
      _isChecking = false;
      _verdict = verdict;
    });
  }

  Future<void> _type() async {
    setState(() => _isAway = true);
    await showCodeSheet(
      context,
      title: 'Enter the code',
      label: 'Pass code',
      hint: 'For a handheld scanner, tap here and scan the pass.',
      action: 'Check pass',
      onSubmit: _check,
    );
    if (mounted) setState(() => _isAway = false);
  }

  Future<void> _listen() async {
    setState(() => _isAway = true);
    await showDoorSoundSheet(context);
    if (mounted) setState(() => _isAway = false);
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
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // With large text, the camera needs the room more.
          if (MediaQuery.textScalerOf(context).scale(1) < 1.5) ...[
            Text(
              'Hold the shopper’s pass inside the frame.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
            if (hasSound) const SizedBox(height: 12),
          ],
          if (hasSound) AppButton('Listen instead', look: Look.dark, onPressed: _listen),
        ],
      ),
      child: CameraView(
        formats: const [BarcodeFormat.qrCode],
        frame: const Size.square(256),
        typeLabel: 'Enter the code',
        onType: _type,
        onCode: _check,
        isPaused: _isChecking || _isAway,
        isBusy: _isChecking,
      ),
    );
  }
}

class _VerdictPage extends StatelessWidget {
  const _VerdictPage(this.verdict, {required this.onNext});

  final Verdict verdict;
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
