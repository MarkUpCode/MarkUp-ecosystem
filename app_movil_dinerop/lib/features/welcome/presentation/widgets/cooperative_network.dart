import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/motion/app_motion.dart';
import '../../data/models/cooperative_partner.dart';
import 'welcome_kit.dart';

/// Red animada "Varias cooperativas, una sola plataforma".
///
/// Tú abajo, Dolarito al centro como la plataforma que conecta y las
/// cooperativas arriba (solo su logo). Primero se arma la red; después tu
/// solicitud viaja como una señal verde que pasa por Dolarito y se reparte
/// a todas las cooperativas a la vez, que responden con un destello.
///
/// Se usa en la bienvenida y en la pestaña de Cooperativas.
class CooperativeNetwork extends StatefulWidget {
  const CooperativeNetwork({
    super.key,
    this.partners = CooperativePartner.initialPartners,
    this.active = true,
    this.dark = false,
  });

  final List<CooperativePartner> partners;

  /// Solo anima mientras está visible; al volver a activarse, se rearma.
  final bool active;

  /// Colores para fondo oscuro (tema oscuro de la app).
  final bool dark;

  @override
  State<CooperativeNetwork> createState() => _CooperativeNetworkState();
}

class _CooperativeNetworkState extends State<CooperativeNetwork>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final AnimationController _flow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );

  bool _reduced = false;

  List<CooperativePartner> get _partners =>
      widget.partners.take(3).toList(growable: false);

  @override
  void initState() {
    super.initState();
    _intro.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_reduced && widget.active) {
        _flow.repeat();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    _sync(restart: false);
  }

  @override
  void didUpdateWidget(covariant CooperativeNetwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _sync(restart: widget.active);
  }

  void _sync({required bool restart}) {
    if (_reduced) {
      _intro.value = 1;
      _flow
        ..stop()
        ..value = 0;
      return;
    }
    if (!widget.active) {
      _flow.stop();
      return;
    }
    if (restart) {
      _flow
        ..stop()
        ..value = 0;
      _intro.forward(from: 0);
    } else if (!_intro.isAnimating && !_intro.isCompleted) {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _flow.dispose();
    super.dispose();
  }

  double _seg(double begin, double end, [Curve curve = Curves.easeOutCubic]) {
    final t = ((_intro.value - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    final partners = _partners;
    final palette = _Palette(dark: widget.dark);
    return Semantics(
      label:
          'Tú envías una sola solicitud; Dolarito la lleva a '
          '${partners.map((p) => p.nombre).join(', ')}.',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final geo = _Geometry(
              w: constraints.maxWidth,
              h: constraints.maxHeight,
              count: partners.length,
            );

            return AnimatedBuilder(
              animation: Listenable.merge([_intro, _flow]),
              builder: (context, _) {
                final backdrop = _seg(0.0, 0.35);
                final hubIn = _seg(0.0, 0.24, Curves.easeOutBack);
                final userIn = _seg(0.10, 0.32, Curves.easeOutBack);
                final trunk = _seg(0.26, 0.44);
                final nodesIn = [
                  for (var i = 0; i < partners.length; i++)
                    _seg(0.36 + i * 0.09, 0.58 + i * 0.09, Curves.easeOutBack),
                ];
                final branches = [
                  for (var i = 0; i < partners.length; i++)
                    _seg(0.46 + i * 0.09, 0.66 + i * 0.09),
                ];
                final badges = [
                  for (var i = 0; i < partners.length; i++)
                    _seg(0.72 + i * 0.07, 0.86 + i * 0.07, Curves.easeOutBack),
                ];
                final running = !_reduced && _intro.isCompleted;
                final f = running ? _flow.value : null;
                final ping = f == null || f < 0.70 ? 0.0 : (f - 0.70) / 0.30;
                final hubPulse = f == null
                    ? 0.0
                    : math.max(0.0, 1 - ((f - 0.36).abs() / 0.10));
                final userPulse = f == null || f > 0.18 ? 0.0 : 1 - f / 0.18;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _NetworkPainter(
                          geo: geo,
                          palette: palette,
                          backdrop: backdrop,
                          trunk: trunk,
                          branches: branches,
                          flow: f,
                        ),
                      ),
                    ),
                    for (var i = 0; i < partners.length; i++)
                      _centered(
                        center: geo.nodes[i],
                        size: geo.nodeSize * 1.6,
                        child: _CooperativeNode(
                          partner: partners[i],
                          size: geo.nodeSize,
                          appear: nodesIn[i],
                          badge: badges[i],
                          ping: ping,
                          palette: palette,
                        ),
                      ),
                    _centered(
                      center: geo.hub,
                      size: geo.hubSize * 1.45,
                      child: _Hub(
                        size: geo.hubSize,
                        appear: hubIn,
                        pulse: hubPulse,
                        palette: palette,
                      ),
                    ),
                    _centered(
                      center: geo.user,
                      size: geo.userSize * 2,
                      child: _UserNode(
                        size: geo.userSize,
                        appear: userIn,
                        pulse: userPulse,
                        palette: palette,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _centered({
    required Offset center,
    required double size,
    required Widget child,
  }) {
    return Positioned(
      left: center.dx - size / 2,
      top: center.dy - size / 2,
      width: size,
      height: size,
      child: Center(child: child),
    );
  }
}

// ============================================================================
// PALETA
// ============================================================================

class _Palette {
  const _Palette({required this.dark});

  final bool dark;

  Color get track => dark ? const Color(0xFF1F2B44) : BrandInk.skyLine;
  Color get line => dark ? const Color(0xFF60A5FA) : BrandInk.navy;
  Color get glow => dark ? const Color(0xFF1E3A8A) : BrandInk.sky;
  Color get hubFill => dark ? const Color(0xFF16213A) : BrandInk.sky;
  Color get nodeBorder => dark ? const Color(0xFF2A3754) : BrandInk.line;
  Color get userFill => dark ? const Color(0xFF3B82F6) : BrandInk.navy;
  Color get ring => dark ? const Color(0xFF121826) : BrandInk.white;
  Color get label => dark ? const Color(0xFFBFD3F5) : BrandInk.navy;
}

// ============================================================================
// GEOMETRÍA
// ============================================================================

class _Geometry {
  _Geometry({required this.w, required this.h, required int count})
    : nodeSize = math.min(84.0, math.min(w * 0.22, h * 0.19)),
      hubSize = math.min(136.0, math.min(w * 0.34, h * 0.31)),
      userSize = math.min(60.0, h * 0.14) {
    final topY = nodeSize / 2 + 14;
    nodes = [
      if (count > 0) Offset(w * 0.16, topY + h * 0.07),
      if (count > 1) Offset(w * 0.5, topY),
      if (count > 2) Offset(w * 0.84, topY + h * 0.07),
    ];
    hub = Offset(w / 2, h * 0.52);
    user = Offset(w / 2, h - userSize / 2 - 34);
  }

  final double w;
  final double h;
  final double nodeSize;
  final double hubSize;
  final double userSize;
  late final List<Offset> nodes;
  late final Offset hub;
  late final Offset user;

  Path trunkPath() => Path()
    ..moveTo(user.dx, user.dy - userSize / 2 - 4)
    ..lineTo(hub.dx, hub.dy + hubSize / 2 + 14);

  /// Dolarito → cooperativa i, en curva suave que llega al borde del logo.
  Path branchPath(int i) {
    final node = nodes[i];
    final angle = (node.dx - hub.dx).abs() < 1
        ? 0.0
        : (node.dx < hub.dx ? -0.55 : 0.55);
    final from =
        hub + Offset(math.sin(angle), -math.cos(angle)) * (hubSize / 2 + 2);
    final end = Offset(node.dx, node.dy + nodeSize / 2 + 4);
    final control = Offset(end.dx, from.dy - (from.dy - end.dy) * 0.10);
    return Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
  }
}

// ============================================================================
// FONDO, LÍNEAS Y MONEDAS
// ============================================================================

class _NetworkPainter extends CustomPainter {
  _NetworkPainter({
    required this.geo,
    required this.palette,
    required this.backdrop,
    required this.trunk,
    required this.branches,
    required this.flow,
  });

  final _Geometry geo;
  final _Palette palette;
  final double backdrop;
  final double trunk;
  final List<double> branches;
  final double? flow;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackdrop(canvas);

    final trunkMetric = geo.trunkPath().computeMetrics().first;
    final branchMetrics = [
      for (var i = 0; i < branches.length; i++)
        geo.branchPath(i).computeMetrics().first,
    ];

    // Tú → Dolarito: punteado que "marcha" mientras viaja la solicitud.
    _dashed(canvas, trunkMetric, trunk, (flow ?? 0) * 24);

    // Dolarito → cooperativas: pista suave y trazo azul.
    for (var i = 0; i < branches.length; i++) {
      _branch(canvas, branchMetrics[i], branches[i]);
    }

    final f = flow;
    if (f == null) return;
    if (f < 0.32) {
      _coin(canvas, trunkMetric, Curves.easeInOut.transform(f / 0.32));
    }
    if (f >= 0.40 && f < 0.72) {
      final t = Curves.easeInOut.transform((f - 0.40) / 0.32);
      for (final m in branchMetrics) {
        _coin(canvas, m, t);
      }
    }
  }

  /// Halo suave y anillos concéntricos punteados alrededor de Dolarito.
  void _paintBackdrop(Canvas canvas) {
    if (backdrop <= 0) return;
    final center = geo.hub;
    final r = geo.w * 0.62;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.glow.withValues(alpha: 0.9 * backdrop),
            palette.glow.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
    final dot = Paint()
      ..color = palette.line.withValues(alpha: 0.16 * backdrop);
    for (final ring in [geo.hubSize * 0.95, geo.hubSize * 1.35]) {
      final count = (2 * math.pi * ring / 11).floor();
      for (var k = 0; k < count; k++) {
        final a = k / count * 2 * math.pi;
        canvas.drawCircle(
          center + Offset(math.cos(a), math.sin(a)) * ring * backdrop,
          1.3,
          dot,
        );
      }
    }
  }

  void _dashed(
    Canvas canvas,
    PathMetric metric,
    double progress,
    double shift,
  ) {
    if (progress <= 0) return;
    final length = metric.length * progress;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4
      ..color = palette.line.withValues(alpha: 0.6);
    const dash = 5.0, gap = 7.0;
    var d = -(shift % (dash + gap));
    while (d < length) {
      final a = math.max(0.0, d);
      final b = math.min(d + dash, length);
      if (b > a) canvas.drawPath(metric.extractPath(a, b), paint);
      d += dash + gap;
    }
  }

  void _branch(Canvas canvas, PathMetric metric, double progress) {
    if (progress <= 0) return;
    final part = metric.extractPath(0, metric.length * progress);
    canvas.drawPath(
      part,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7
        ..color = palette.track.withValues(alpha: 0.7),
    );
    final bounds = part.getBounds().inflate(4);
    canvas.drawPath(
      part,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.4
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            palette.line.withValues(alpha: 0.85),
            palette.line.withValues(alpha: 0.55),
          ],
        ).createShader(bounds),
    );
  }

  void _coin(Canvas canvas, PathMetric metric, double t) {
    final tangent = metric.getTangentForOffset(metric.length * t);
    if (tangent == null) return;
    final p = tangent.position;
    for (var k = 1; k <= 5; k++) {
      final back = metric.getTangentForOffset(
        math.max(0, metric.length * t - k * 6),
      );
      if (back == null) continue;
      canvas.drawCircle(
        back.position,
        6.0 - k,
        Paint()..color = BrandInk.green.withValues(alpha: 0.30 - k * 0.05),
      );
    }
    canvas.drawCircle(
      p,
      12,
      Paint()..color = BrandInk.green.withValues(alpha: 0.18),
    );
    canvas.drawCircle(p, 7, Paint()..color = BrandInk.green);
    canvas.drawCircle(
      p,
      4.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFB7F0D3),
    );
    canvas.drawCircle(
      p,
      7,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFF0A6B43),
    );
  }

  @override
  bool shouldRepaint(covariant _NetworkPainter old) => true;
}

// ============================================================================
// NODOS
// ============================================================================

class _Hub extends StatelessWidget {
  const _Hub({
    required this.size,
    required this.appear,
    required this.pulse,
    required this.palette,
  });

  final double size;
  final double appear;
  final double pulse;
  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: appear.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: appear * (1 + pulse * 0.05),
        child: SizedBox(
          width: size * 1.45,
          height: size * 1.45,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * (1.04 + pulse * 0.26),
                height: size * (1.04 + pulse * 0.26),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: BrandInk.greenBright.withValues(alpha: 0.16 * pulse),
                ),
              ),
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: const [
                      BrandInk.navy,
                      Color(0xFF2563EB),
                      BrandInk.navy,
                      Color(0xFF3B82F6),
                      BrandInk.navy,
                    ],
                    transform: GradientRotation(pulse * math.pi),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: BrandInk.navy.withValues(alpha: 0.16),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(4),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.hubFill,
                    border: Border.all(color: palette.ring, width: 3),
                  ),
                  padding: EdgeInsets.all(size * 0.09),
                  child: Image.asset(
                    'assets/images/dolarito/dolarito_excited.png',
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
              Positioned(
                bottom: size * 0.225 - 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: BrandInk.navy,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.ring, width: 2),
                  ),
                  child: Text(
                    'DINEROP',
                    style: brandText(
                      size: 10.5,
                      weight: 800,
                      color: BrandInk.white,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CooperativeNode extends StatelessWidget {
  const _CooperativeNode({
    required this.partner,
    required this.size,
    required this.appear,
    required this.badge,
    required this.ping,
    required this.palette,
  });

  final CooperativePartner partner;
  final double size;
  final double appear;
  final double badge;
  final double ping;
  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    final asset = partner.assetPath;
    final Widget logo = asset == null
        ? const Icon(Icons.account_balance_rounded, color: BrandInk.navy)
        : asset.endsWith('.svg')
        ? SvgPicture.asset(asset, fit: BoxFit.contain)
        : Image.asset(asset, fit: BoxFit.contain);

    return Opacity(
      opacity: appear.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: appear,
        child: SizedBox(
          width: size * 1.6,
          height: size * 1.6,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (ping > 0)
                Container(
                  width: size * (1 + ping * 0.5),
                  height: size * (1 + ping * 0.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: BrandInk.green.withValues(alpha: (1 - ping) * 0.10),
                    border: Border.all(
                      color: BrandInk.green.withValues(alpha: (1 - ping) * 0.8),
                      width: 2,
                    ),
                  ),
                ),
              Container(
                width: size,
                height: size,
                padding: EdgeInsets.all(size * 0.13),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // El logo siempre va sobre blanco, también en tema oscuro.
                  color: BrandInk.white,
                  border: Border.all(color: palette.nodeBorder, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: BrandInk.navy.withValues(alpha: 0.10),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: logo,
              ),
              Positioned(
                left: size * 0.3 + size * 0.6,
                top: size * 0.3 - 2,
                child: Transform.scale(
                  scale: badge,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: BrandInk.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.ring, width: 2.5),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: BrandInk.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserNode extends StatelessWidget {
  const _UserNode({
    required this.size,
    required this.appear,
    required this.pulse,
    required this.palette,
  });

  final double size;
  final double appear;
  final double pulse;
  final _Palette palette;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: appear.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: appear,
        child: SizedBox(
          width: size * 2,
          height: size * 2,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (pulse > 0)
                Container(
                  width: size * (1 + (1 - pulse) * 0.6),
                  height: size * (1 + (1 - pulse) * 0.6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: palette.userFill.withValues(alpha: pulse * 0.5),
                      width: 2,
                    ),
                  ),
                ),
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.userFill,
                  border: Border.all(color: palette.ring, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: BrandInk.navy.withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.person_rounded,
                  size: size * 0.52,
                  color: BrandInk.white,
                ),
              ),
              Positioned(
                bottom: 0,
                child: Text(
                  'Tú',
                  style: brandText(size: 14, weight: 800, color: palette.label),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
