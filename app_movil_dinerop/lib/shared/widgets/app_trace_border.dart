import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/motion/app_motion.dart';

/// Contorno que se colorea poco a poco alrededor de una tarjeta.
///
/// Al aparecer, una línea de [color] recorre el filo con una chispa en la
/// punta. Al cerrarse, una onda suave cruza la tarjeta desde [waveOrigin] y
/// el contorno queda como un borde tenue del mismo color. Solo es
/// decoración: no cambia el tamaño ni recibe toques. Con movimiento reducido
/// se muestra directamente el borde final.
class AppTraceBorder extends StatefulWidget {
  const AppTraceBorder({
    super.key,
    required this.child,
    required this.color,
    this.radius = 18,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1300),
    this.wave = true,
    this.waveOrigin = Alignment.centerLeft,
    this.settledAlpha = 0.32,
  });

  final Widget child;
  final Color color;
  final double radius;
  final Duration delay;
  final Duration duration;
  final bool wave;
  final Alignment waveOrigin;

  /// Opacidad del borde que queda cuando termina la animación.
  final double settledAlpha;

  @override
  State<AppTraceBorder> createState() => _AppTraceBorderState();
}

class _AppTraceBorderState extends State<AppTraceBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _started = false;
  ScrollPosition? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (AppMotion.reduced(context)) {
      _run.value = 1;
      return;
    }
    Future.delayed(widget.delay, () {
      if (!mounted) return;
      if (_isVisible()) {
        _run.forward();
      } else {
        // Fuera de pantalla: espera a que el usuario llegue con el scroll.
        _scroll = Scrollable.maybeOf(context)?.position;
        _scroll?.addListener(_onScroll);
        if (_scroll == null) _run.forward();
      }
    });
  }

  bool _isVisible() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return true;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    // Visible cuando al menos un tercio de la tarjeta entra en pantalla.
    return top + box.size.height / 3 < screen && top + box.size.height > 0;
  }

  void _onScroll() {
    if (!mounted || !_isVisible()) return;
    _scroll?.removeListener(_onScroll);
    _scroll = null;
    _run.forward();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_onScroll);
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _TracePainter(
        progress: _run,
        color: widget.color,
        radius: widget.radius,
        wave: widget.wave,
        waveOrigin: widget.waveOrigin,
        settledAlpha: widget.settledAlpha,
      ),
      child: widget.child,
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({
    required this.progress,
    required this.color,
    required this.radius,
    required this.wave,
    required this.waveOrigin,
    required this.settledAlpha,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final double radius;
  final bool wave;
  final Alignment waveOrigin;
  final double settledAlpha;

  static const _traceEnd = 0.68;

  Color get _bright => Color.lerp(color, Colors.white, 0.35)!;

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    if (p <= 0) return;

    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(radius),
    );
    final trace = Curves.easeInOutCubic.transform(
      (p / _traceEnd).clamp(0.0, 1.0),
    );
    final w = ((p - _traceEnd) / (1 - _traceEnd)).clamp(0.0, 1.0);

    // Onda: nace en el origen y cruza la tarjeta, recortada a su forma.
    if (wave && w > 0 && w < 1) {
      final eased = Curves.easeOut.transform(w);
      final origin = waveOrigin.alongSize(size);
      final reach = math.sqrt(
        size.width * size.width + size.height * size.height,
      );
      final r = math.max(1.0, reach * eased);
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawCircle(
        origin,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              _bright.withValues(alpha: 0),
              _bright.withValues(alpha: 0.08 * (1 - eased)),
              _bright.withValues(alpha: 0.20 * (1 - eased)),
            ],
            stops: const [0, 0.8, 1],
          ).createShader(Rect.fromCircle(center: origin, radius: r)),
      );
      canvas.drawCircle(
        origin,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = _bright.withValues(alpha: 0.40 * (1 - eased)),
      );
      canvas.restore();
    }

    final metric = (Path()..addRRect(rrect)).computeMetrics().first;
    final length = metric.length;

    // Cuando termina, el trazo vivo se funde en un borde tenue.
    final fade = Curves.easeOut.transform(w);
    final strokeAlpha = 1 - (1 - settledAlpha) * fade;
    final drawn = trace >= 1
        ? (Path()..addRRect(rrect))
        : metric.extractPath(0, length * trace);

    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = _bright.withValues(alpha: 0.22 * (1 - fade))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: [
            color.withValues(alpha: strokeAlpha),
            _bright.withValues(alpha: strokeAlpha),
            color.withValues(alpha: strokeAlpha),
            _bright.withValues(alpha: strokeAlpha),
            color.withValues(alpha: strokeAlpha),
          ],
        ).createShader(rect),
    );

    // Chispa en la punta mientras recorre.
    if (trace < 1) {
      final tangent = metric.getTangentForOffset(length * trace);
      if (tangent != null) {
        canvas.drawCircle(
          tangent.position,
          6,
          Paint()
            ..color = _bright.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawCircle(tangent.position, 2.3, Paint()..color = Colors.white);
        canvas.drawCircle(
          tangent.position,
          2.3,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TracePainter old) =>
      old.color != color || old.radius != radius;
}

/// Anillos que salen de un punto, como ondas en el agua. Se usa detrás del
/// paso actual de una solicitud para indicar que está en marcha. Emite cuatro
/// ondas al aparecer y se detiene.
class AppPulseRings extends StatefulWidget {
  const AppPulseRings({
    super.key,
    required this.child,
    required this.color,
    this.size = 20,
    this.spread = 12,
  });

  final Widget child;
  final Color color;
  final double size;
  final double spread;

  @override
  State<AppPulseRings> createState() => _AppPulseRingsState();
}

class _AppPulseRingsState extends State<AppPulseRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating && _pulse.value == 0) {
      // Unas pocas ondas al aparecer y luego calma: avisa sin distraer.
      _pulse.repeat(count: 4);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RingsPainter(
        t: _pulse,
        color: widget.color,
        base: widget.size / 2,
        spread: widget.spread,
      ),
      child: widget.child,
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter({
    required this.t,
    required this.color,
    required this.base,
    required this.spread,
  }) : super(repaint: t);

  final Animation<double> t;
  final Color color;
  final double base;
  final double spread;

  @override
  void paint(Canvas canvas, Size size) {
    if (!t.isAnimating) return;
    final center = size.center(Offset.zero);
    for (var k = 0; k < 2; k++) {
      final p = (t.value + k * 0.5) % 1.0;
      final eased = Curves.easeOut.transform(p);
      canvas.drawCircle(
        center,
        base + spread * eased,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = color.withValues(alpha: 0.5 * (1 - p)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter old) =>
      old.color != color || old.base != base;
}
