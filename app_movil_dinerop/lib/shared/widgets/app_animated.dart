import 'package:flutter/material.dart';

import '../../core/motion/app_motion.dart';

/// Cambia suavemente entre estados (carga → datos → error) con un fundido y un
/// leve desplazamiento vertical. Úsalo alrededor de un `AsyncValue.when`.
///
/// Cada estado debe tener un [Key] distinto (p. ej. `ValueKey('loading')`)
/// o ser de un tipo de widget distinto para que se dispare la transición.
class AppFadeSwitcher extends StatelessWidget {
  const AppFadeSwitcher({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.medium);
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.standard,
      alignment: alignment,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exit,
        layoutBuilder: (current, previous) =>
            Stack(alignment: alignment, children: [...previous, ?current]),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Hace aparecer a su hijo con fundido + desplazamiento hacia arriba la
/// primera vez que se construye. Con [index] se escalona la entrada de
/// elementos de una lista (el retraso se limita para listas largas).
class AppFadeSlideIn extends StatelessWidget {
  const AppFadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 16,
  });

  final Widget child;

  /// Posición en la lista; cada índice retrasa ~50 ms (máximo 6 escalones).
  final int index;

  /// Distancia en píxeles desde la que sube el elemento.
  final double offset;

  static const _step = 50;
  static const _maxSteps = 6;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return child;

    final delayMs = _step * index.clamp(0, _maxSteps);
    final totalMs = AppMotion.medium.inMilliseconds + delayMs;
    final start = delayMs / totalMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(start, 1, curve: AppMotion.enter),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, offset * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}

/// Escala levemente hacia abajo mientras se mantiene presionado, para dar
/// respuesta táctil inmediata en tarjetas y botones personalizados.
class AppPressScale extends StatefulWidget {
  const AppPressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<AppPressScale> createState() => _AppPressScaleState();
}

class _AppPressScaleState extends State<AppPressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: AppMotion.of(context, const Duration(milliseconds: 110)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
