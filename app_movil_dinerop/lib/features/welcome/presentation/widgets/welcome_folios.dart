import 'package:flutter/material.dart';

import '../../../../core/motion/app_motion.dart';
import '../../../../shared/widgets/app_animated.dart';
import '../../data/models/cooperative_partner.dart';
import 'cooperative_network.dart';
import 'welcome_kit.dart';

/// Esqueleto común de una pantalla de bienvenida: titular, lo que dice
/// Dolarito en un globo de diálogo y el bloque propio de cada pantalla.
class _Folio extends StatelessWidget {
  const _Folio({
    required this.headline,
    required this.speech,
    required this.child,
  });

  final String headline;
  final String speech;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 380;
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
          child: Column(
            children: [
              AppFadeSlideIn(child: _SpeechBubble(text: speech)),
              SizedBox(height: compact ? 14 : 20),
              AppFadeSlideIn(
                index: 1,
                child: Semantics(
                  header: true,
                  child: Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: brandText(
                      size: compact ? 25 : 29,
                      weight: 800,
                      color: BrandInk.navyDeep,
                      height: 1.12,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              SizedBox(height: compact ? 16 : 22),
              AppFadeSlideIn(index: 2, child: child),
            ],
          ),
        );
      },
    );
  }
}

/// Globo de diálogo de Dolarito, con la punta hacia él.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomPaint(size: const Size(22, 10), painter: _BubbleTailPainter()),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: BrandInk.sky,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: brandText(size: 15, color: BrandInk.navy, height: 1.45),
          ),
        ),
      ],
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.2,
        size.width / 2,
        0,
      )
      ..quadraticBezierTo(
        size.width * 0.6,
        size.height * 0.2,
        size.width,
        size.height,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = BrandInk.sky);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Tarjeta blanca con borde suave, la superficie base de la bienvenida.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: BrandInk.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BrandInk.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F3A7D),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ============================================================================
// PANTALLA 1: QUÉ ES DINEROP
// ============================================================================

class WelcomeIdentityFolio extends StatelessWidget {
  const WelcomeIdentityFolio({super.key});

  static const _steps = [
    ('Simulas tu crédito', 'Monto, plazo y cuota en minutos.'),
    ('Completas tu perfil', 'Una sola vez, para todas las cooperativas.'),
    ('Recibes ofertas', 'Comparas y eliges la que más te conviene.'),
  ];

  @override
  Widget build(BuildContext context) {
    return _Folio(
      speech:
          '¡Hola! Soy Dolarito. Te ayudo a encontrar crédito en cooperativas '
          'sin ir de oficina en oficina.',
      headline: 'Una solicitud,\nvarias cooperativas',
      child: _Card(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
        child: Column(
          children: [
            for (var i = 0; i < _steps.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i == _steps.length - 1
                                ? BrandInk.green
                                : BrandInk.navy,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: brandText(
                              size: 14,
                              weight: 800,
                              color: BrandInk.white,
                            ),
                          ),
                        ),
                        if (i < _steps.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              color: BrandInk.skyLine,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 5, bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _steps[i].$1,
                              style: brandText(
                                size: 15.5,
                                weight: 700,
                                color: BrandInk.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _steps[i].$2,
                              style: brandText(
                                size: 13.5,
                                color: BrandInk.slate,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PANTALLA 2: SEGURIDAD
// ============================================================================

/// Pantalla de seguridad: tres garantías que se verifican una a una. En cada
/// tarjeta un contorno verde recorre el filo; al cerrarse, una onda cruza la
/// tarjeta y el ítem queda marcado con un check verde. Al final aparece
/// "Entorno seguro verificado". Con `active` en falso la secuencia espera; al
/// volver a la pantalla empieza de nuevo. Con movimiento reducido todo aparece
/// ya verificado.
class WelcomeTrustFolio extends StatefulWidget {
  const WelcomeTrustFolio({super.key, this.active = true});

  final bool active;

  @override
  State<WelcomeTrustFolio> createState() => _WelcomeTrustFolioState();
}

class _WelcomeTrustFolioState extends State<WelcomeTrustFolio>
    with SingleTickerProviderStateMixin {
  static const _items = [
    (
      Icons.lock_outline_rounded,
      Icons.lock_rounded,
      'Conexión cifrada',
      'Todo lo que envías viaja protegido.',
    ),
    (
      Icons.shield_outlined,
      Icons.shield_rounded,
      'Datos cifrados y protegidos',
      'Solo se comparten con tu autorización.',
    ),
    (
      Icons.account_balance_outlined,
      Icons.account_balance_rounded,
      'Respaldo legal',
      'Constituida en Ecuador, bajo la SEPS y la Superintendencia de Bancos.',
    ),
  ];

  // Línea de tiempo: espera inicial, un tramo por tarjeta y el cierre.
  static const _leadMs = 450;
  static const _itemMs = 1500;
  static const _tailMs = 600;
  static const _totalMs = _leadMs + _itemMs * 3 + _tailMs;

  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _totalMs),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(restart: false);
  }

  @override
  void didUpdateWidget(covariant WelcomeTrustFolio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) _sync(restart: widget.active);
  }

  void _sync({required bool restart}) {
    if (AppMotion.reduced(context)) {
      _run.value = 1;
    } else if (widget.active) {
      if (restart || _run.value == 0) _run.forward(from: 0);
    } else {
      _run.stop();
      _run.value = 0;
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  /// Avance (0..1) de la tarjeta [i] dentro de la línea de tiempo.
  double _progressOf(int i) {
    final ms = _run.value * _totalMs - _leadMs - i * _itemMs;
    return (ms / _itemMs).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return _Folio(
      speech: 'Antes de pedirte un solo dato, mira cómo lo cuidamos.',
      headline: 'Tus datos, protegidos',
      child: AnimatedBuilder(
        animation: _run,
        builder: (context, _) {
          final allDone = _progressOf(_items.length - 1) >= 1;
          return Column(
            children: [
              for (var i = 0; i < _items.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _VerifyCard(
                  progress: _progressOf(i),
                  icon: _items[i].$1,
                  doneIcon: _items[i].$2,
                  title: _items[i].$3,
                  body: _items[i].$4,
                ),
              ],
              const SizedBox(height: 18),
              _VerifiedSummary(visible: allDone),
            ],
          );
        },
      ),
    );
  }
}

/// Una garantía. `progress` 0..1:
/// - 0.00–0.62: el contorno verde recorre el filo, con una chispa en la punta.
/// - 0.62–1.00: el contorno queda cerrado y una onda verde cruza la tarjeta.
/// - Desde 0.62 el ítem pasa a verificado: ícono verde y check.
class _VerifyCard extends StatelessWidget {
  const _VerifyCard({
    required this.progress,
    required this.icon,
    required this.doneIcon,
    required this.title,
    required this.body,
  });

  static const _traceEnd = 0.62;
  static const radius = 18.0;

  final double progress;
  final IconData icon;
  final IconData doneIcon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final trace = (progress / _traceEnd).clamp(0.0, 1.0);
    final wave = ((progress - _traceEnd) / (1 - _traceEnd)).clamp(0.0, 1.0);
    final done = progress >= _traceEnd;
    final working = progress > 0 && !done;
    final motion = AppMotion.of(context, const Duration(milliseconds: 380));

    return Semantics(
      label: '$title. $body${done ? '. Verificado' : ''}',
      child: ExcludeSemantics(
        child: CustomPaint(
          foregroundPainter: _EdgeTracePainter(
            trace: Curves.easeInOutCubic.transform(trace),
            wave: Curves.easeOut.transform(wave),
            radius: radius,
          ),
          child: AnimatedContainer(
            duration: motion,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            decoration: BoxDecoration(
              color: BrandInk.white,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: BrandInk.line),
              boxShadow: [
                BoxShadow(
                  color: (done ? BrandInk.green : BrandInk.navy).withValues(
                    alpha: done ? 0.10 : 0.05,
                  ),
                  blurRadius: done ? 22 : 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                // Ícono: gris azulado en espera, verde al verificar.
                AnimatedContainer(
                  duration: motion,
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: done ? BrandInk.greenSoft : BrandInk.sky,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: AnimatedSwitcher(
                    duration: motion,
                    child: Icon(
                      done ? doneIcon : icon,
                      key: ValueKey(done),
                      size: 22,
                      color: done ? BrandInk.green : BrandInk.navy,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: brandText(
                          size: 15.5,
                          weight: 700,
                          color: BrandInk.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        body,
                        style: brandText(
                          size: 13,
                          color: BrandInk.slate,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _StatusMark(done: done, working: working),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Marca de estado: aro gris en espera, aro verde que late mientras se
/// verifica y check verde al terminar.
class _StatusMark extends StatelessWidget {
  const _StatusMark({required this.done, required this.working});

  final bool done;
  final bool working;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (done) {
      child = Container(
        key: const ValueKey('done'),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [BrandInk.greenBright, BrandInk.green],
          ),
          boxShadow: [
            BoxShadow(
              color: BrandInk.green.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(Icons.check_rounded, size: 18, color: BrandInk.white),
      );
    } else {
      child = Container(
        key: ValueKey(working),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: working
                ? BrandInk.green.withValues(alpha: 0.55)
                : BrandInk.line,
            width: 2,
          ),
        ),
      );
    }
    return AnimatedSwitcher(
      duration: AppMotion.of(context, const Duration(milliseconds: 420)),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: child,
    );
  }
}

/// Dibuja el contorno verde que recorre el filo de la tarjeta y la onda.
class _EdgeTracePainter extends CustomPainter {
  _EdgeTracePainter({
    required this.trace,
    required this.wave,
    required this.radius,
  });

  final double trace;
  final double wave;
  final double radius;

  static const _deep = Color(0xFF0D8A56);
  static const _bright = Color(0xFF2BD98C);

  @override
  void paint(Canvas canvas, Size size) {
    if (trace <= 0) return;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(radius),
    );

    // Onda: nace en el ícono y cruza la tarjeta, recortada a su forma.
    if (wave > 0 && wave < 1) {
      canvas.save();
      canvas.clipRRect(rrect);
      final origin = Offset(36, size.height / 2);
      final reach = size.width * 1.05;
      final r = reach * wave;
      canvas.drawCircle(
        origin,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              _bright.withValues(alpha: 0),
              _bright.withValues(alpha: 0.10 * (1 - wave)),
              _bright.withValues(alpha: 0.22 * (1 - wave)),
            ],
            stops: const [0, 0.82, 1],
          ).createShader(Rect.fromCircle(center: origin, radius: r)),
      );
      canvas.drawCircle(
        origin,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _bright.withValues(alpha: 0.45 * (1 - wave)),
      );
      canvas.restore();
    }

    // Recorrido del filo, empezando arriba a la izquierda.
    final path = Path()..addRRect(rrect);
    final metric = path.computeMetrics().first;
    final length = metric.length;
    final drawn = metric.extractPath(0, length * trace);
    final shader = const SweepGradient(
      colors: [_deep, _bright, _deep, _bright, _deep],
    ).createShader(rect);

    // Brillo suave bajo la línea.
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = _bright.withValues(alpha: trace >= 1 ? 0.14 : 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );

    // Chispa en la punta mientras recorre.
    if (trace < 1) {
      final tangent = metric.getTangentForOffset(length * trace);
      if (tangent != null) {
        canvas.drawCircle(
          tangent.position,
          7,
          Paint()
            ..color = _bright.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
        canvas.drawCircle(
          tangent.position,
          2.6,
          Paint()..color = BrandInk.white,
        );
        canvas.drawCircle(
          tangent.position,
          2.6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = _bright,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EdgeTracePainter old) =>
      old.trace != trace || old.wave != wave;
}

/// Cierre: aparece cuando las tres garantías están verificadas.
class _VerifiedSummary extends StatelessWidget {
  const _VerifiedSummary({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final motion = AppMotion.of(context, const Duration(milliseconds: 480));
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: motion,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.3),
        duration: motion,
        curve: Curves.easeOutCubic,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_rounded, size: 16, color: BrandInk.green),
            const SizedBox(width: 6),
            Text(
              'Entorno seguro verificado',
              style: brandText(
                size: 13.5,
                weight: 700,
                color: BrandInk.green,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// PANTALLA 3: COOPERATIVAS ALIADAS
// ============================================================================

/// "Varias cooperativas. Una sola plataforma.": la red animada con Dolarito
/// al centro, uniendo tu solicitud con las cooperativas aliadas.
class WelcomeCooperativesFolio extends StatelessWidget {
  const WelcomeCooperativesFolio({
    super.key,
    this.partners = CooperativePartner.initialPartners,
    this.active = true,
  });

  final List<CooperativePartner> partners;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final title = Column(
      children: [
        AppFadeSlideIn(
          child: Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Varias cooperativas.\n'),
                  TextSpan(
                    text: 'Una sola plataforma.',
                    style: brandText(
                      size: 29,
                      weight: 800,
                      color: BrandInk.navy,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: brandText(
                size: 29,
                weight: 800,
                color: BrandInk.navyDeep,
                height: 1.12,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        AppFadeSlideIn(
          index: 1,
          child: Text(
            'Envías tu solicitud una vez. Dolarito la lleva a todas las '
            'cooperativas aliadas y tú eliges la mejor oferta.',
            textAlign: TextAlign.center,
            style: brandText(size: 15, color: BrandInk.slate, height: 1.45),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final network = CooperativeNetwork(partners: partners, active: active);
        // En pantallas bajas o con letra grande, todo se desplaza y la red
        // conserva un alto mínimo.
        if (constraints.maxHeight < 560) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                title,
                const SizedBox(height: 16),
                SizedBox(height: 380, child: network),
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Column(
            children: [
              title,
              const SizedBox(height: 20),
              Expanded(child: network),
            ],
          ),
        );
      },
    );
  }
}
