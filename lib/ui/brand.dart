import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The lime tile with the mark: a barcode line and a "b" with an eye.
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _IconPainter());
}

class _IconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tile = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width * 0.24));
    canvas.drawRRect(tile, Paint()..color = lime);
    final scale = size.height * 0.55 / 96;
    canvas
      ..translate(size.width / 2 - 38.5 * scale, size.height / 2 - 48 * scale)
      ..scale(scale);
    final dark = Paint()..color = ink;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 7, 96), const Radius.circular(3.5)),
        dark,
      )
      ..drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTWH(15, 0, 18, 65),
          topLeft: const Radius.circular(9),
          topRight: const Radius.circular(9),
        ),
        dark,
      )
      ..drawCircle(const Offset(46, 65), 31, dark)
      ..drawCircle(const Offset(54, 58), 6.5, Paint()..color = lime);
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) => false;
}

/// Bip the chipmunk, kept for rare moments: an empty bag, a paid one and the back of a receipt.
class Bip extends StatelessWidget {
  const Bip({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size * 0.84), painter: _BipPainter());
}

class _BipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 100)
      ..translate(0, -8);
    final fur = Paint()..color = const Color(0xFFD96A33);
    final dark = Paint()..color = ink;
    final cream = Paint()..color = const Color(0xFFFFF1D8);

    final head = Path()
      ..moveTo(50, 14)
      ..cubicTo(68, 14, 76, 27, 76, 42)
      ..cubicTo(88, 44, 95, 53, 95, 64)
      ..cubicTo(95, 78, 85, 87, 72, 87)
      ..lineTo(28, 87)
      ..cubicTo(15, 87, 5, 78, 5, 64)
      ..cubicTo(5, 53, 12, 44, 24, 42)
      ..cubicTo(24, 27, 32, 14, 50, 14)
      ..close();
    canvas
      ..drawCircle(const Offset(30, 27), 11, fur)
      ..drawCircle(const Offset(70, 27), 11, fur)
      ..drawPath(head, fur);

    // The stripes start at the edge of the head.
    canvas
      ..save()
      ..clipPath(head);
    for (final (left, bottom) in [(37.0, 37.0), (47.0, 44.0), (57.0, 37.0)]) {
      canvas.drawRRect(RRect.fromLTRBR(left, 5, left + 6, bottom, const Radius.circular(3)), dark);
    }
    canvas.restore();

    for (final x in [36.0, 64.0]) {
      canvas.drawCircle(Offset(x, 55), 4.5, dark);
    }
    for (final x in [28.0, 72.0]) {
      canvas.drawCircle(Offset(x, 70), 11.5, cream);
    }
    final nose = Path()
      ..addPolygon(const [Offset(45.5, 62), Offset(54.5, 62), Offset(50, 67.5)], true);
    canvas
      ..drawPath(nose, dark)
      ..drawPath(
        nose,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_BipPainter oldDelegate) => false;
}
