/// Decides which camera readings count as a new scan. The camera reads the same code many times
/// while it is in view: that is one scan. It counts again once it has been out of view for a while.
class CodeGate {
  CodeGate({this.gap = const Duration(milliseconds: 1500)});

  final Duration gap;
  String? _last;
  DateTime? _seenAt;

  bool isNew(String code, DateTime now) {
    final isSame = code == _last && now.difference(_seenAt!) <= gap;
    _last = code;
    _seenAt = now;
    return !isSame;
  }
}
