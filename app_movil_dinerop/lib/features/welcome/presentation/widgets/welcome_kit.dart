import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/motion/app_motion.dart';
import '../../../../shared/widgets/app_animated.dart';

/// Colores de la bienvenida: blanco como color principal, azul DINEROP como
/// secundario y verde (el de la flecha del logo) solo en detalles: checks,
/// barras de progreso y señales de avance.
abstract final class BrandInk {
  static const Color white = Color(0xFFFFFFFF);
  static const Color navy = Color(0xFF0F3A7D);
  static const Color navyDeep = Color(0xFF0A2540);
  static const Color sky = Color(0xFFEBF2FC);
  static const Color skyLine = Color(0xFFD5E3F7);
  static const Color green = Color(0xFF0D8A56);
  static const Color greenBright = Color(0xFF22C07E);
  static const Color greenSoft = Color(0xFFE8F8F1);
  static const Color ink = Color(0xFF0F172A);
  static const Color slate = Color(0xFF475569);
  static const Color line = Color(0xFFE2E8F0);
}

/// Texto de la bienvenida en Archivo.
TextStyle brandText({
  required double size,
  double weight = 400,
  Color color = BrandInk.ink,
  double? height,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: 'Archivo',
    fontSize: size,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontVariations: [FontVariation('wght', weight)],
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

// ============================================================================
// MARCA
// ============================================================================

/// Ícono de la app y nombre DINEROP.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.iconSize = 32, this.textSize = 18});

  final double iconSize;
  final double textSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'DINEROP',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(iconSize * 0.26),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: iconSize,
                height: iconSize,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: iconSize * 0.32),
            Text(
              'DINEROP',
              style: brandText(
                size: textSize,
                weight: 800,
                color: BrandInk.navy,
                letterSpacing: textSize * 0.08,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Indicador compacto de conexión segura, junto a la marca.
class SecureBadge extends StatelessWidget {
  const SecureBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Conexión segura',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: BrandInk.greenSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_rounded, size: 12, color: BrandInk.green),
              const SizedBox(width: 4),
              Text(
                'Segura',
                style: brandText(
                  size: 11.5,
                  weight: 700,
                  color: BrandInk.green,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// DOLARITO
// ============================================================================

/// Expresiones de Dolarito en `assets/images/dolarito/`.
enum DolaritoPose { greeting, explaining, proud, waiting, security }

/// Dolarito sobre un círculo azul suave con un aro fijo. Cuando cambia la
/// pose, la nueva entra con un leve salto. Solo con `spinning` (splash) un
/// arco verde gira como indicador de carga; en la bienvenida el aro es quieto
/// para no parecer una barra de progreso.
class DolaritoStage extends StatefulWidget {
  const DolaritoStage({
    super.key,
    required this.pose,
    required this.size,
    this.spinning = false,
  });

  final DolaritoPose pose;
  final double size;
  final bool spinning;

  @override
  State<DolaritoStage> createState() => _DolaritoStageState();
}

class _DolaritoStageState extends State<DolaritoStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSpin();
  }

  @override
  void didUpdateWidget(covariant DolaritoStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncSpin();
  }

  void _syncSpin() {
    if (widget.spinning && !AppMotion.reduced(context)) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Círculo azul suave.
            Container(
              width: size * 0.86,
              height: size * 0.86,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0xFFF4F8FE), BrandInk.sky],
                ),
              ),
            ),
            // Aro: quieto, o con arco verde girando mientras carga.
            AnimatedBuilder(
              animation: _spin,
              builder: (context, _) => CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(
                  rotation: _spin.value * 2 * math.pi,
                  spinning: widget.spinning,
                ),
              ),
            ),
            // Dolarito.
            AnimatedSwitcher(
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 420),
              ),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween(begin: 0.86, end: 1.0).animate(animation),
                  child: child,
                ),
              ),
              child: Image.asset(
                'assets/images/dolarito/dolarito_${widget.pose.name}.png',
                key: ValueKey(widget.pose),
                width: size * 0.74,
                height: size * 0.74,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.rotation, required this.spinning});

  final double rotation;
  final bool spinning;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.47;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Aro de fondo, azul muy claro.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = BrandInk.skyLine,
    );

    if (!spinning) {
      // Anillo punteado interior, fijo: decoración, no progreso.
      final inner = radius - 9;
      final dots = Paint()..color = BrandInk.navy.withValues(alpha: 0.14);
      final count = (2 * math.pi * inner / 9).floor();
      for (var k = 0; k < count; k++) {
        final a = k / count * 2 * math.pi;
        canvas.drawCircle(
          center + Offset(math.cos(a), math.sin(a)) * inner,
          1.2,
          dots,
        );
      }
      return;
    }

    // Arco verde que gira: solo mientras la app carga.
    canvas.drawArc(
      rect,
      -math.pi / 2 + rotation,
      math.pi * 0.55,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = BrandInk.green,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.rotation != rotation || old.spinning != spinning;
}

// ============================================================================
// BOTÓN PRINCIPAL
// ============================================================================

/// Botón azul DINEROP con la flecha en un círculo claro.
class BrandButton extends StatelessWidget {
  const BrandButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppPressScale(
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: BrandInk.navy,
            foregroundColor: BrandInk.white,
            padding: const EdgeInsets.fromLTRB(24, 0, 8, 0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.fast),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    style: brandText(
                      size: 17,
                      weight: 700,
                      color: BrandInk.white,
                    ),
                  ),
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: BrandInk.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: BrandInk.white,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
