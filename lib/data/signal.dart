import 'package:flutter/services.dart';

/// Tells people that something worked or not, without looking at the phone.
abstract final class Signal {
  static const _channel = MethodChannel('bipmunk/signal');

  /// A beep and a short tap.
  static void ok() {
    HapticFeedback.mediumImpact().ignore();
    _send('beep', orElse: () => SystemSound.play(SystemSoundType.click));
  }

  /// Two strong buzzes.
  static void failed() => _send('buzz', orElse: HapticFeedback.heavyImpact);

  static void _send(String method, {required Future<void> Function() orElse}) =>
      _channel.invokeMethod<void>(method).catchError((_) => orElse()).ignore();
}
