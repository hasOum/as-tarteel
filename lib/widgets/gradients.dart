import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The coloured card at the top of a page, with the palette's gradient.
class GradientCard extends StatelessWidget {
  const GradientCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
        color: context.palette.main,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        // Ink, not DecoratedBox: taps inside the card still show their ripple.
        child: Ink(decoration: BoxDecoration(gradient: context.palette.gradient), child: child),
      );
}

/// The palette's gradient behind an app bar: `AppBar(flexibleSpace: const GradientBar())`.
class GradientBar extends StatelessWidget {
  const GradientBar({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(gradient: context.palette.bar),
        child: const SizedBox.expand(),
      );
}

/// The soft gradient behind a page's cards.
class GradientBody extends StatelessWidget {
  const GradientBody({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(gradient: context.palette.page(Theme.of(context).brightness)),
        child: Material(type: MaterialType.transparency, child: child),
      );
}

/// A round badge in the app's colour, with a dark icon or number.
class GradientBadge extends StatelessWidget {
  const GradientBadge({super.key, required this.child, this.radius = 20});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: context.palette.gradient),
        child: CircleAvatar(
          radius: radius,
          backgroundColor: Colors.transparent,
          foregroundColor: context.palette.onMain,
          child: child,
        ),
      );
}

/// A progress bar filled with a gradient, gold unless [gradient] is given.
class GradientProgress extends StatelessWidget {
  const GradientProgress({super.key, required this.value, this.minHeight = 8, this.radius = 6, this.gradient = AppGradients.gold, this.track});
  final double value;
  final double minHeight;
  final double radius;
  final Gradient gradient;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          height: minHeight,
          color: track ?? context.palette.onMainTrack,
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: v,
            heightFactor: 1,
            child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
          ),
        ),
      ),
    );
  }
}

/// A ring from the top, clockwise, whose colour runs from [from] to [to] along the filled part.
class GradientRingPainter extends CustomPainter {
  const GradientRingPainter({required this.value, required this.from, required this.to, required this.track, required this.stroke});
  final double value;
  final Color from;
  final Color to;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(r, 0, math.pi * 2, false, paint..color = track);
    final v = value.clamp(0.0, 1.0);
    if (v == 0) return;
    // The round caps reach a little past both ends, so the gradient starts before the top.
    final cap = stroke / r.shortestSide;
    final sweep = math.pi * 2 * v;
    paint
      ..color = Colors.black // The shader takes its opacity from here.
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        // A full ring comes back to its first colour, so there is no seam at the top.
        colors: v == 1 ? [from, to, from] : [from, to],
        endAngle: v == 1 ? math.pi * 2 : math.min(sweep + cap * 2, math.pi * 2),
        transform: GradientRotation(-math.pi / 2 - (v == 1 ? 0 : cap)),
      ).createShader(r);
    canvas.drawArc(r, -math.pi / 2, sweep, false, paint);
  }

  @override
  bool shouldRepaint(GradientRingPainter old) =>
      old.value != value || old.from != from || old.to != to || old.track != track || old.stroke != stroke;
}
