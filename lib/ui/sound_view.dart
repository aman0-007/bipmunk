import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'brand.dart';
import 'theme.dart';

enum SoundScene {
  /// Bip sings, and the waves go out.
  sending,

  /// The door's chipmunk listens, and the waves come in.
  listening,

  /// Both are happy.
  accepted,

  refused,
}

/// What a sound sheet shows: a picture, what to do and what is going on.
class SoundView extends StatelessWidget {
  const SoundView({
    super.key,
    required this.scene,
    required this.title,
    required this.text,
    this.detail,
    this.status,
    required this.actions,
  });

  final SoundScene scene;
  final String title;
  final String text;
  final String? detail;

  /// What is going on right now.
  final String? status;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: SizedBox(
          height: 200,
          child: switch (scene) {
            SoundScene.sending => const _Waves(
              isInward: false,
              child: Bip(size: 112, mood: BipMood.singing),
            ),
            SoundScene.listening => const _Waves(
              isInward: true,
              child: DoorBip(size: 112, mood: BipMood.listening),
            ),
            SoundScene.accepted => const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Bip(size: 116, mood: BipMood.happy),
                _Badge(LucideIcons.check, background: lime, color: ink),
                DoorBip(size: 116, mood: BipMood.happy),
              ],
            ),
            SoundScene.refused => const Center(
              child: _Badge(LucideIcons.x, background: refuse, color: Colors.white, size: 112),
            ),
          },
        ),
      ),
      const SizedBox(height: 12),
      ConstrainedBox(
        // Keeps the buttons in place while the words change.
        constraints: const BoxConstraints(minHeight: 128),
        child: Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Text(title, style: context.text.headlineLarge, textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(
                text,
                style: TextStyle(color: context.colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              if (detail case final detail?) ...[
                const SizedBox(height: 6),
                Text(detail, style: context.text.headlineSmall, textAlign: TextAlign.center),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      if (status case final status?)
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(status, style: context.text.titleMedium, textAlign: TextAlign.center),
          ),
        ),
      for (final action in actions) ...[const SizedBox(height: 4), action],
    ],
  );
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, {required this.background, required this.color, this.size = 64});

  final IconData icon;
  final Color background;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: background),
    child: Icon(icon, size: size * 0.56, color: color),
  );
}

/// Rings around [child] that move away from it, or towards it.
class _Waves extends StatefulWidget {
  const _Waves({required this.isInward, required this.child});

  final bool isInward;
  final Widget child;

  @override
  State<_Waves> createState() => _WavesState();
}

class _WavesState extends State<_Waves> with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _time.stop();
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(
      painter: _WavesPainter(_time, isInward: widget.isInward),
      child: Align(alignment: const Alignment(0, 0.85), child: widget.child),
    ),
  );
}

class _WavesPainter extends CustomPainter {
  _WavesPainter(this.time, {required this.isInward}) : super(repaint: time);

  final Animation<double> time;
  final bool isInward;

  @override
  void paint(Canvas canvas, Size size) {
    const rings = 4;
    const nearest = 70.0;
    const farthest = 164.0;
    final center = Offset(size.width / 2, size.height * 0.66);
    for (var i = 0; i < rings; i++) {
      final progress = (i + (isInward ? 1 - time.value : time.value)) / rings;
      // Strongest next to whoever sings: Bip here, or the phone outside of the picture.
      final strength = isInward ? progress : 1 - progress;
      final edge = isInward ? (progress * rings).clamp(0.0, 1.0) : 1.0;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: nearest + (farthest - nearest) * progress),
        2.8, // From the lower left over the top to the lower right
        3.82,
        false,
        Paint()
          ..color = lime.withValues(alpha: strength * edge)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_WavesPainter oldDelegate) => oldDelegate.isInward != isInward;
}
