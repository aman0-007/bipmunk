import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../format.dart';
import 'brand.dart';
import 'theme.dart';

/// A receipt as a till prints it: dark on white paper, in both themes, with torn edges.
class PaperReceipt extends StatelessWidget {
  const PaperReceipt(this.order, {super.key});

  final Order order;

  static const _text = TextStyle(
    fontFamily: 'IBMPlexMono',
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: ink,
  );
  static final _bold = _text.copyWith(fontWeight: FontWeight.w700);
  static final _quiet = _text.copyWith(color: const Color(0xFF6A605A));

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PaperPainter(),
    child: Stack(
      children: [
        // Bip as a watermark, faint enough to read over.
        const Positioned.fill(
          child: IgnorePointer(
            child: Center(child: Opacity(opacity: 0.1, child: Bip(size: 220))),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 36, 20, 40),
          child: DefaultTextStyle(
            style: _text,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: AppIcon(size: 52)),
                const SizedBox(height: 10),
                Text(
                  'bipmunk',
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge!.copyWith(color: ink, height: 1.2),
                ),
                if (order.paidAt case final paidAt?)
                  Text(printedDate(paidAt), textAlign: TextAlign.center, style: _quiet),
                Text('Order ${order.number}', textAlign: TextAlign.center, style: _quiet),
                const _Dashes(),
                for (final (index, item) in order.items.indexed) ...[
                  if (index > 0) const SizedBox(height: 12),
                  _Line(item.name, money(item.quantity * item.unitCents), style: _bold),
                  Text('${item.quantity} × ${money(item.unitCents)}', style: _quiet),
                ],
                const _Dashes(),
                _Line('Subtotal', money(order.subtotalCents)),
                const SizedBox(height: 4),
                _Line('Tax', money(order.taxCents)),
                const SizedBox(height: 8),
                _Line('TOTAL', money(order.totalCents), style: _bold.copyWith(fontSize: 22)),
                if (order.exitedAt != null || order.refundedAt != null) ...[
                  const _Dashes(),
                  for (final (label, date) in [
                    ('Left store', order.exitedAt),
                    ('Refunded', order.refundedAt),
                  ])
                    if (date != null) _Line(label, printedDate(date), style: _quiet),
                ],
                const _Dashes(),
                Text(
                  'Thank you!',
                  textAlign: TextAlign.center,
                  style: _bold.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                Text('See you again soon.', textAlign: TextAlign.center, style: _quiet),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// A label and an amount, which moves below the label when both do not fit.
class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.style});

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 16,
    children: [
      Text(label, style: style),
      Text(value, style: style),
    ],
  );
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: CustomPaint(size: const Size(double.infinity, 1.5), painter: _DashPainter()),
  );
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF8F867F);
    // Spaced so that the line ends with a whole dash.
    const dash = 6.0;
    final gaps = ((size.width - dash) / 10).floor();
    final step = (size.width - dash) / gaps;
    for (var i = 0; i <= gaps; i++) {
      canvas.drawRect(Rect.fromLTWH(i * step, 0, dash, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}

/// White paper with a zigzag along the top and the bottom.
class _PaperPainter extends CustomPainter {
  static const _depth = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final teeth = (size.width / 14).round();
    final half = size.width / teeth / 2;
    final paper = Path()..moveTo(0, _depth);
    for (var i = 0; i < teeth; i++) {
      paper
        ..lineTo((2 * i + 1) * half, 0)
        ..lineTo((2 * i + 2) * half, _depth);
    }
    for (var i = teeth - 1; i >= 0; i--) {
      paper
        ..lineTo((2 * i + 2) * half, size.height - _depth)
        ..lineTo((2 * i + 1) * half, size.height);
    }
    paper
      ..lineTo(0, size.height - _depth)
      ..close();
    canvas.drawPath(paper, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_PaperPainter oldDelegate) => false;
}
