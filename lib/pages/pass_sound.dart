import 'package:material_ui/material_ui.dart';
import 'package:noctule/noctule.dart';

import '../app.dart';
import '../data/sound.dart';
import '../ui/sound_view.dart';
import '../ui/widgets.dart';

/// Sends a shopper's pass by sound. Completes with true once the door has let them out.
Future<bool> showPassSoundSheet(
  BuildContext context, {
  required String orderId,
  required TokenKey ticket,
}) async =>
    await showAppSheet<bool>(
      context,
      title: 'Your exit pass',
      child: _PassSound(orderId: orderId, ticket: ticket),
    ) ??
    false;

class _PassSound extends StatefulWidget {
  const _PassSound({required this.orderId, required this.ticket});

  final String orderId;
  final TokenKey ticket;

  @override
  State<_PassSound> createState() => _PassSoundState();
}

class _PassSoundState extends State<_PassSound> {
  late final AppLifecycleListener _lifecycle;
  String _status = 'Getting ready';
  bool _isSending = false;
  bool _isHidden = false;

  /// Whether the current try was cut off by hiding the app.
  bool _wasHidden = false;
  bool _isOut = false;
  SoundProblem? _problem;

  @override
  void initState() {
    super.initState();
    // Android gives hidden apps silence, so stop then and go on afterwards.
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _isHidden = _wasHidden = true;
        Noctule.instance.stop().ignore();
      },
      onShow: () {
        _isHidden = false;
        _send();
      },
    );
    _send();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    Noctule.instance.stop().ignore();
    super.dispose();
  }

  Future<void> _send() async {
    if (_isSending || _isOut) return;
    _isSending = true;
    _wasHidden = false;
    setState(() {
      _problem = null;
      _status = 'Getting ready';
    });
    try {
      await SoundProblem.check();
      if (!mounted) return;
      final result = await Noctule.instance.sendToken(widget.ticket, onProgress: _showProgress);
      final isHeard = result.status == TicketStatus.verified;
      if (isHeard) _show('Heard. Waiting for the store');
      // The door may have counted a pass whose answer got lost, so ask the store either way.
      _isOut = await _isLetOut(tries: isHeard ? 15 : 1);
      if (!_isOut) _problem = _explain(result);
    } catch (error) {
      _problem = SoundProblem.of(error);
    }
    _isSending = false;
    if (!mounted) return;
    setState(() {});
    // The app was hidden and shown again before the old try had ended.
    if (_wasHidden && !_isHidden) await _send();
  }

  void _show(String status) {
    if (mounted) setState(() => _status = status);
  }

  void _showProgress(SendProgress progress) => _show(switch (progress.step) {
    SendStep.waiting => 'Waiting for a quiet moment',
    SendStep.playing => progress.attempt > 1 ? 'Trying again, louder' : 'Sending your pass',
    SendStep.listening => 'Listening for the door',
  });

  /// Whether the store has let this order out. Asks once a second.
  Future<bool> _isLetOut({required int tries}) async {
    final api = context.api;
    for (var i = 0; i < tries && mounted; i++) {
      if (i > 0) await Future<void>.delayed(const Duration(seconds: 1));
      try {
        if ((await api.getOrder(widget.orderId)).exitedAt != null) return true;
      } catch (_) {
        // Offline here. The door's phone still knows.
      }
    }
    return false;
  }

  static SoundProblem _explain(TicketResult result) => switch (result.status) {
    TicketStatus.verified => const SoundProblem(
      'Look at the door’s phone',
      'It heard your pass, and shows if you can go.',
    ),
    TicketStatus.expired => const SoundProblem(
      'Check your phone’s clock',
      'Set the date and time to automatic, then try again.',
    ),
    TicketStatus.failed => SoundProblem.of(result.error!),
    TicketStatus.channelBusy => const SoundProblem(
      'It is too loud here',
      'Try again, or use the QR code.',
    ),
    _ => const SoundProblem(
      'The door did not hear you',
      'Hold the phones closer, take off a thick case, or use the QR code.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    if (_isOut) {
      return SoundView(
        scene: SoundScene.accepted,
        title: 'You can go',
        text: 'Your pass was checked. Thank you!',
        actions: [AppButton('Done', onPressed: () => Navigator.pop(context, true))],
      );
    }
    final qr = AppButton(
      'Show the QR code instead',
      look: Look.quiet,
      onPressed: () => Navigator.pop(context, false),
    );
    if (_problem case final problem?) {
      return SoundView(
        scene: SoundScene.refused,
        title: problem.title,
        text: problem.text,
        actions: [
          AppButton('Try again', onPressed: _send),
          qr,
        ],
      );
    }
    return SoundView(
      scene: SoundScene.sending,
      title: 'Hold near the door phone',
      text: 'Keep the phones close until you see a tick.',
      status: _status,
      actions: [qr],
    );
  }
}
