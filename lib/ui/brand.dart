import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// The mark on a tile: a barcode line and a "b" with an eye. Lime in the light theme, dark in the
/// dark one.
class AppIcon extends StatelessWidget {
  const AppIcon({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: switch (Theme.of(context).brightness) {
      Brightness.light => const _IconPainter(tile: lime, mark: ink),
      Brightness.dark => _IconPainter(
        tile: Theme.of(context).colorScheme.surfaceContainer,
        mark: lime,
      ),
    },
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter({required this.tile, required this.mark});

  final Color tile;
  final Color mark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width * 0.24)),
      Paint()..color = tile,
    );
    final scale = size.height * 0.55 / 96;
    canvas
      ..translate(size.width / 2 - 38.5 * scale, size.height / 2 - 48 * scale)
      ..scale(scale);
    final dark = Paint()..color = mark;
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
      ..drawCircle(const Offset(54, 58), 6.5, Paint()..color = tile);
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) =>
      oldDelegate.tile != tile || oldDelegate.mark != mark;
}

enum BipMood { calm, singing, listening, happy }

/// Bip the chipmunk, kept for rare moments: an empty bag, a paid one, the back of a receipt and
/// passes sent by sound.
class Bip extends StatelessWidget {
  const Bip({super.key, required this.size, this.mood = BipMood.calm});

  final double size;
  final BipMood mood;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size, size * 0.84),
    painter: _BipPainter(mood, fur: const Color(0xFFD96A33), hasCap: false),
  );
}

/// Bip's colleague at the door, with a cap.
class DoorBip extends StatelessWidget {
  const DoorBip({super.key, required this.size, this.mood = BipMood.calm});

  final double size;
  final BipMood mood;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size, size * 0.98),
    painter: _BipPainter(mood, fur: const Color(0xFF8A5636), hasCap: true),
  );
}

class _BipPainter extends CustomPainter {
  const _BipPainter(this.mood, {required this.fur, required this.hasCap});

  final BipMood mood;
  final Color fur;
  final bool hasCap;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 100)
      ..translate(0, hasCap ? 6 : -8);
    final fur = Paint()..color = this.fur;
    final dark = Paint()..color = ink;
    final cream = Paint()..color = const Color(0xFFFFF1D8);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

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
    if (!hasCap) {
      canvas
        ..drawCircle(const Offset(30, 27), 11, fur)
        ..drawCircle(const Offset(70, 27), 11, fur);
    }
    canvas.drawPath(head, fur);

    if (hasCap) {
      _drawCap(canvas);
    } else {
      // The stripes start at the edge of the head.
      canvas
        ..save()
        ..clipPath(head);
      for (final (left, bottom) in [(37.0, 37.0), (47.0, 44.0), (57.0, 37.0)]) {
        canvas.drawRRect(
          RRect.fromLTRBR(left, 5, left + 6, bottom, const Radius.circular(3)),
          dark,
        );
      }
      canvas.restore();
    }

    for (final x in [36.0, 64.0]) {
      if (mood == BipMood.singing || mood == BipMood.happy) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 5.5, 56.5)
            ..quadraticBezierTo(x, 50.5, x + 5.5, 56.5),
          line,
        );
      } else {
        canvas.drawCircle(Offset(x, 55), 4.5, dark);
      }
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

    switch (mood) {
      case BipMood.calm:
        break;
      case BipMood.listening:
        canvas.drawCircle(const Offset(50, 76), 2.6, dark);
      case BipMood.singing:
        canvas
          ..drawOval(Rect.fromCenter(center: const Offset(50, 77), width: 13, height: 14), dark)
          ..drawOval(
            Rect.fromCenter(center: const Offset(50, 80.5), width: 8, height: 5.6),
            Paint()..color = const Color(0xFFF08A66),
          );
      case BipMood.happy:
        canvas.drawPath(
          Path()
            ..moveTo(44, 74)
            ..quadraticBezierTo(50, 80, 56, 74),
          line,
        );
    }
  }

  /// Covers the top of the head and both ears, with the logo's "b" on the front.
  static void _drawCap(Canvas canvas) {
    final crown = Path()
      ..moveTo(15, 35)
      ..cubicTo(13, 10, 27, -5, 50, -5)
      ..cubicTo(73, -5, 87, 10, 85, 35)
      ..close();
    final dark = Paint()..color = ink;
    canvas
      ..drawPath(crown, Paint()..color = lime)
      // A darker peak, so that the cap also shows against lime and white.
      ..drawRRect(
        RRect.fromLTRBR(8, 30, 92, 40, const Radius.circular(5)),
        Paint()..color = const Color(0xFFA9C233),
      )
      ..save()
      ..translate(40, 3)
      ..scale(0.235);
    canvas
      ..drawRRect(RRect.fromLTRBR(0, 0, 9, 96, const Radius.circular(4.5)), dark)
      ..drawRRect(RRect.fromLTRBR(17, 0, 35, 65, const Radius.circular(9)), dark)
      ..drawCircle(const Offset(48, 65), 31, dark)
      ..drawCircle(const Offset(56, 58), 6.5, Paint()..color = lime)
      ..restore();
  }

  @override
  bool shouldRepaint(_BipPainter oldDelegate) => oldDelegate.mood != mood;
}
