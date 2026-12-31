import 'package:flutter/foundation.dart';
import 'package:noctule/noctule.dart';

/// Whether this phone can send and hear passes. Noctule has no iPhone version yet.
bool get hasSound => defaultTargetPlatform == TargetPlatform.android;

/// Something the person can fix before sound works, in words that can be shown to them.
class SoundProblem implements Exception {
  const SoundProblem(this.title, this.text);

  factory SoundProblem.of(Object error) => switch (error) {
    SoundProblem() => error,
    NoctuleException(:final problem?) => SoundProblem._audio(problem),
    _ => const SoundProblem('Sound did not work', 'Try again, or use the QR code.'),
  };

  factory SoundProblem._audio(AudioProblem problem) => switch (problem.code) {
    AudioProblemCode.microphonePermissionMissing => const SoundProblem(
      'Let this phone listen',
      'It needs the microphone to hear the other phone. Nothing is recorded. '
          'Allow it in your phone settings, or use the QR code.',
    ),
    AudioProblemCode.audioRouteBlocked => const SoundProblem(
      'Disconnect your headphones',
      'The sound must come from this phone’s own speaker.',
    ),
    AudioProblemCode.speakerMuted => const SoundProblem(
      'Turn up the volume',
      'Use the volume keys, then try again.',
    ),
    AudioProblemCode.audioFocusLost ||
    AudioProblemCode.microphoneUnavailable ||
    AudioProblemCode.playbackStopped => const SoundProblem(
      'Another app is using the sound',
      'Finish the call or close the other app, then try again.',
    ),
    _ => SoundProblem('Sound did not work', problem.advice),
  };

  final String title;
  final String text;

  /// Asks for the microphone and throws a [SoundProblem] if something is in the way.
  static Future<void> check() async {
    await Noctule.instance.requestMicrophone();
    final problem = await Noctule.instance.preflight();
    if (problem != null) throw SoundProblem._audio(problem);
  }
}
