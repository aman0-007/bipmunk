import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noctule/noctule.dart';

import '../app.dart';
import '../data/api.dart';
import '../data/sound.dart';
import '../data/verdict.dart';
import '../ui/sound_view.dart';
import '../ui/widgets.dart';

/// Hears one shopper's pass after another, until it is closed.
Future<void> showDoorSoundSheet(BuildContext context) =>
    showAppSheet<void>(context, title: 'Door check', child: const _DoorSound());

class _DoorSound extends StatefulWidget {
  const _DoorSound();

  @override
  State<_DoorSound> createState() => _DoorSoundState();
}

class _DoorSoundState extends State<_DoorSound> {
  static const _showOkFor = Duration(seconds: 6);

  late final AppLifecycleListener _lifecycle;
  StreamSubscription<GateEvent>? _passes;
  StreamSubscription<AudioProblem?>? _interruptions;
  Timer? _okTimer;

  /// Changes with each start and stop, so that an older start knows it is no longer wanted.
  int _run = 0;

  /// Passes are checked one after another, in the order they were heard.
  Future<void> _checks = Future.value();
  bool _isListening = false;
  bool _isChecking = false;
  int _letOut = 0;
  Verdict? _verdict;
  SoundProblem? _problem;

  @override
  void initState() {
    super.initState();
    // Android gives hidden apps silence, so stop then and go on afterwards.
    _lifecycle = AppLifecycleListener(onHide: _stop, onShow: _start);
    _start();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _okTimer?.cancel();
    _stop();
    super.dispose();
  }

  Future<void> _stop() async {
    _run++;
    _isListening = false;
    final (passes, interruptions) = (_passes, _interruptions);
    _passes = _interruptions = null;
    await passes?.cancel();
    await interruptions?.cancel();
  }

  Future<void> _start() async {
    await _stop();
    if (!mounted) return;
    final run = _run;
    setState(() => _problem = null);
    try {
      final keys = await context.api.getSoundDoorKeys();
      if (run != _run) return;
      await SoundProblem.check();
      if (run != _run) return;
      // The store decides whether a pass was used, because other doors and the QR code count too.
      _passes = Noctule.instance
          .listen(keys, singleUse: false)
          .listen(_onPass, onError: _fail, cancelOnError: true);
      _interruptions = Noctule.instance.interruptions().listen(
        (problem) => setState(() => _isListening = problem == null),
        onError: (_) {},
      );
      setState(() => _isListening = true);
    } catch (error) {
      if (run == _run) _fail(error);
    }
  }

  void _fail(Object error) {
    _stop().ignore();
    setState(
      () => _problem = error is ApiException
          ? SoundProblem('Could not start', error.message)
          : SoundProblem.of(error),
    );
  }

  void _onPass(GateEvent event) {
    switch (event.type) {
      case GateEventType.accepted:
        _checks = _checks.then((_) => _check(event.subjectId!));
      case GateEventType.expired:
        _show((
          isOk: false,
          title: 'Their clock is wrong',
          text: 'Ask them to set the date and time to automatic, or scan the QR code.',
          detail: null,
        ));
      default: // Noise, or the same sound again
    }
  }

  Future<void> _check(int passNumber) async {
    if (!mounted) return;
    _okTimer?.cancel();
    setState(() {
      _isChecking = true;
      _verdict = null;
    });
    final verdict = await verdictOf(context.api.checkSoundPass(passNumber));
    if (!mounted) return;
    _isChecking = false;
    if (verdict.isOk) _letOut++;
    _show(verdict);
  }

  void _show(Verdict verdict) {
    _okTimer?.cancel();
    setState(() => _verdict = verdict);
    if (verdict.isOk) {
      HapticFeedback.mediumImpact().ignore();
      // So that nobody takes it for the next shopper's answer.
      _okTimer = Timer(_showOkFor, () => setState(() => _verdict = null));
    } else {
      HapticFeedback.heavyImpact().ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final qr = AppButton(
      'Scan the QR code instead',
      look: Look.quiet,
      onPressed: () => Navigator.pop(context),
    );
    if (_problem case final problem?) {
      return SoundView(
        scene: SoundScene.refused,
        title: problem.title,
        text: problem.text,
        actions: [
          AppButton('Try again', onPressed: _start),
          qr,
        ],
      );
    }
    final status = !_isListening
        ? 'Not listening yet'
        : _isChecking
        ? 'Checking'
        : _letOut > 0
        ? 'Ready for the next, $_letOut let out'
        : 'Waiting for a pass';
    if (_verdict case final verdict?) {
      return SoundView(
        scene: verdict.isOk ? SoundScene.accepted : SoundScene.refused,
        title: verdict.title,
        text: verdict.text,
        detail: verdict.detail,
        status: status,
        actions: [qr],
      );
    }
    return SoundView(
      scene: SoundScene.listening,
      title: _isChecking ? 'Pass heard' : 'Listening',
      text: 'Ask the shopper to hold their phone close to yours.',
      status: status,
      actions: [qr],
    );
  }
}
