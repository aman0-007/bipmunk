import '../format.dart';
import 'api.dart';
import 'models.dart';

/// What to tell staff about a pass.
typedef Verdict = ({bool isOk, String title, String text, String? detail});

/// Waits for the store's answer about a pass and puts it in words.
Future<Verdict> verdictOf(Future<ExitCheck> check) async {
  try {
    final exit = await check;
    return (
      isOk: true,
      title: 'Let them go',
      text: 'Paid',
      detail: '${things(exit.itemCount)}, ${money(exit.totalCents)}',
    );
  } catch (error) {
    final (title, text) = _explain(error);
    return (isOk: false, title: title, text: text, detail: null);
  }
}

(String, String) _explain(Object error) {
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
