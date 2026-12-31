import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noctule/noctule.dart' show TokenKey;
import 'package:qr_flutter/qr_flutter.dart';

import '../app.dart';
import '../data/models.dart';
import '../data/sound.dart';
import '../format.dart';
import '../ui/brand.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'pass_sound.dart';

/// The code staff scan at the door, renewed for as long as it is on the screen.
class PassPage extends StatefulWidget {
  const PassPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<PassPage> createState() => _PassPageState();
}

class _PassPageState extends State<PassPage> {
  static const _renewBefore = Duration(seconds: 30);

  Order? _order;
  ExitPass? _pass;
  Object? _error;
  Timer? _renewTimer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _load();
    // Timers stop while the phone sleeps, so check the pass again when it wakes.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final pass = _pass;
        if (pass != null && pass.expiresAt.difference(DateTime.now()) < _renewBefore) _load();
      },
    );
  }

  @override
  void dispose() {
    _renewTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _renewTimer?.cancel();
    final api = context.api;
    try {
      // The door may have used the pass meanwhile, so read the order again each time.
      final order = await api.getOrder(widget.orderId);
      final pass = order.canShowPass ? await api.issueExitPass(order.id) : null;
      if (!mounted) return;
      setState(() {
        _order = order;
        _pass = pass;
        _error = null;
      });
      if (pass == null) return;
      final renewIn = pass.expiresAt.difference(DateTime.now()) - _renewBefore;
      _renewTimer = Timer(renewIn < _renewBefore ? _renewBefore : renewIn, _load);
    } catch (error) {
      if (!mounted) return;
      // Keep showing a pass that still works.
      final isStillGood = _pass?.expiresAt.isAfter(DateTime.now()) ?? false;
      if (isStillGood) {
        _renewTimer = Timer(const Duration(seconds: 10), _load);
      } else {
        setState(() => _error = error);
      }
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  Future<void> _sendBySound(TokenKey ticket) async {
    final isOut = await showPassSoundSheet(context, orderId: widget.orderId, ticket: ticket);
    if (!mounted) return;
    isOut ? _close() : await _load();
  }

  void _close() => context.go('/receipts');

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) => didPop ? null : _close(),
    child: AppPage(
      end: AppIconButton(LucideIcons.x, label: 'Close', onPressed: _close),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_pass?.soundTicket case final ticket? when hasSound && _error == null)
            AppButton('Use sound instead', look: Look.dark, onPressed: () => _sendBySound(ticket)),
          AppButton(
            'See receipt',
            look: Look.quiet,
            onPressed: () => context.push('/receipts/${widget.orderId}'),
          ),
        ],
      ),
      child: _content(context),
    ),
  );

  Widget _content(BuildContext context) {
    if (_error case final error?) return LoadFailed(error, onRetry: _retry);
    final order = _order;
    if (order == null) return const Loading();
    final pass = _pass;
    if (pass == null) {
      return Message(
        title: 'No pass needed',
        text: order.exitedAt == null
            ? 'Only a paid receipt has an exit pass.'
            : 'This was checked at the door. ${dayAndTime(order.exitedAt!)}.',
      );
    }

    final quiet = TextStyle(color: context.colors.onSurfaceVariant);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const Bip(size: 96),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                'Paid. Off you go.',
                style: context.text.headlineLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 4),
            Text('Show this at the door', style: quiet),
            const SizedBox(height: 24),
            // Always dark on white, because scanners struggle with light codes.
            QrImageView(
              data: pass.token,
              size: 288,
              padding: const EdgeInsets.all(14),
              backgroundColor: Colors.white,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: ink),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: ink,
              ),
              semanticsLabel: 'Exit pass QR code',
            ),
            const SizedBox(height: 24),
            Text('${things(order.itemCount)}, ${money(order.totalCents)}'),
            Text('Good until ${time(pass.expiresAt)}', style: quiet),
          ],
        ),
      ),
    );
  }
}
