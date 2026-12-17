import 'package:flutter/material.dart';

import '../../core/motion/app_motion.dart';

/// Aplica un brillo animado (shimmer) a todos los [AppSkeletonBox] que
/// contenga. Un solo controlador anima el grupo completo, así todas las
/// piezas brillan sincronizadas y el costo es mínimo.
class AppShimmer extends StatefulWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Con "reducir movimiento" activo se muestra el esqueleto estático.
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF2A3442) : const Color(0xFFE7ECF2);
    final highlight = isDark
        ? const Color(0xFF3A4656)
        : const Color(0xFFF6F8FB);

    return Semantics(
      label: 'Cargando',
      liveRegion: true,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) => ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
              transform: _SlideGradient(_controller.value),
            ).createShader(bounds),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.percent);

  final double percent;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (percent * 2 - 1), 0, 0);
}

/// Bloque gris de un esqueleto de carga. Úsalo dentro de [AppShimmer].
class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    super.key,
    this.width,
    this.height = 12,
    this.radius = 8,
  });

  /// Círculo (avatar, ícono).
  const AppSkeletonBox.circle({super.key, required double size})
    : width = size,
      height = size,
      radius = 999;

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      // El color real lo pinta el shader de AppShimmer.
      color: const Color(0xFFE7ECF2),
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// Tarjeta esqueleto genérica: ícono + dos líneas de texto + etiqueta.
/// Imita las tarjetas de solicitudes/créditos para que el cambio a los datos
/// reales no provoque saltos de diseño.
class AppSkeletonCard extends StatelessWidget {
  const AppSkeletonCard({super.key, this.height = 92});

  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: height,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B2430) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0xFF2A3442) : const Color(0xFFE8EDF3),
        ),
      ),
      child: const Row(
        children: [
          AppSkeletonBox(width: 44, height: 44, radius: 12),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.7,
                  child: AppSkeletonBox(height: 13),
                ),
                SizedBox(height: 9),
                FractionallySizedBox(
                  widthFactor: 0.45,
                  child: AppSkeletonBox(height: 10),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          AppSkeletonBox(width: 56, height: 22, radius: 99),
        ],
      ),
    );
  }
}

/// Lista de [AppSkeletonCard] con brillo, lista para usar como estado de
/// carga de cualquier listado.
class AppSkeletonList extends StatelessWidget {
  const AppSkeletonList({
    super.key,
    this.itemCount = 4,
    this.itemHeight = 92,
    this.padding = const EdgeInsets.all(20),
    this.scrollable = true,
  });

  final int itemCount;
  final double itemHeight;
  final EdgeInsetsGeometry padding;

  /// Si es `false` se devuelve una columna (para usar dentro de otro scroll).
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (var i = 0; i < itemCount; i++) ...[
        if (i > 0) const SizedBox(height: 12),
        AppSkeletonCard(height: itemHeight),
      ],
    ];
    return AppShimmer(
      child: scrollable
          ? ListView(
              padding: padding,
              physics: const NeverScrollableScrollPhysics(),
              children: items,
            )
          : Padding(
              padding: padding,
              child: Column(mainAxisSize: MainAxisSize.min, children: items),
            ),
    );
  }
}
