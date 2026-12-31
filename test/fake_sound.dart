import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noctule/noctule.dart';

/// Plays the part of Noctule's Android side: a speaker and a microphone that do what they are told.
class FakeSound {
  FakeSound.install() {
    _messenger.setMockMethodCallHandler(_channel, _answer);
    // Noctule lives as long as the app, so forget what it was waiting for in the last test.
    Noctule.instance.configure().ignore();
    addTearDown(() => _messenger.setMockMethodCallHandler(_channel, null));
  }

  static const _channel = MethodChannel('noctule');
  static TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  /// What is in the way, for example `{'code': 'speakerMuted', 'advice': '...'}`.
  Map<String, Object?>? problem;

  /// The calls that are still running, by method.
  final _running = <String, int>{};
  final _arguments = <String, Map<Object?, Object?>>{};

  bool isRunning(String method) => _running.containsKey(method);
  Map<Object?, Object?> argumentsOf(String method) => _arguments[method]!;

  Future<Object?> _answer(MethodCall call) async {
    switch (call.method) {
      case 'requestMicrophone':
        return problem?['code'] != 'microphonePermissionMissing';
      case 'cancel':
        _running.removeWhere((_, id) => id == call.arguments);
      case 'start':
        final {
          'id': int id,
          'method': String method,
          'arguments': Map<Object?, Object?> arguments,
        } = call.arguments as Map;
        _running[method] = id;
        _arguments[method] = arguments;
        switch (method) {
          case 'configure':
            unawaited(finish(method));
          case 'preflight':
            unawaited(finish(method, problem));
          case 'stop':
            unawaited(finish(method));
            for (final other in ['sendToken', 'listen', 'interruptions']) {
              if (isRunning(other)) {
                unawaited(
                  _emit(other, 'error', {'code': 'cancelled', 'message': 'Stopped'}, isLast: true),
                );
              }
            }
        }
    }
    return null;
  }

  Future<void> finish(String method, [Object? value]) => _emit(method, 'done', value, isLast: true);

  /// The door has answered a ticket.
  Future<void> answerTicket(String status) =>
      finish('sendToken', {'status': status, 'error': null});

  /// This phone has heard a ticket.
  Future<void> hear(String type, [int? passNumber]) =>
      _emit('listen', 'value', {'type': type, 'subjectId': passNumber});

  Future<void> _emit(String method, String type, Object? value, {bool isLast = false}) {
    final id = isLast ? _running.remove(method) : _running[method];
    return _messenger.handlePlatformMessage(
      _channel.name,
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('event', {'id': id, 'type': type, 'value': value}),
      ),
      (_) {},
    );
  }
}
