import 'package:flutter/material.dart';

import '../../core/motion/app_motion.dart';

class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.label = 'Cargando...'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        const SizedBox(height: 12),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );

    if (AppMotion.reduced(context)) return Center(child: content);

    // Las cargas rápidas (< ~150 ms) no llegan a mostrar el indicador, lo que
    // evita parpadeos; las más lentas aparecen con un fundido suave.
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 420),
        curve: const Interval(0.35, 1, curve: Curves.easeOut),
        child: content,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
        ),
      ),
    );
  }
}
