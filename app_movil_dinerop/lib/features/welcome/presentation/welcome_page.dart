import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/motion/app_motion.dart';
import '../../auth/presentation/auth_controller.dart';
import 'widgets/welcome_folios.dart';
import 'widgets/welcome_kit.dart';

/// Bienvenida en formato de historias, sobre fondo blanco.
///
/// Dolarito queda fijo arriba y cambia de expresión en cada pantalla; debajo,
/// lo que dice en un globo y el contenido de la pantalla. Avanza sola, se pausa al mantener presionado y se navega tocando los
/// bordes, con el botón principal o con "Saltar".
class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  final PageController _pageController = PageController();

  int _currentPage = 0;
  Timer? _autoPlayTimer;
  bool _isPaused = false;
  bool _isFinishing = false;
  bool _isPageChanging = false;

  static const int _pageCount = 3;

  /// Tiempo por pantalla: la de seguridad deja terminar su verificación.
  static const List<Duration> _screenDurations = [
    Duration(seconds: 6),
    Duration(seconds: 9),
    Duration(seconds: 7),
  ];

  static const List<DolaritoPose> _poses = [
    DolaritoPose.greeting,
    DolaritoPose.security,
    DolaritoPose.proud,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startAutoPlay();
    });
  }

  // ---------------------------------------------------------------------------
  // AUTOPLAY
  // ---------------------------------------------------------------------------

  void _startAutoPlay() {
    _cancelAutoPlay();
    if (!mounted || _isPaused || _isFinishing) return;
    _autoPlayTimer = Timer(
      _screenDurations[_currentPage],
      _handleAutoPlayFinished,
    );
  }

  void _cancelAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
  }

  void _handleAutoPlayFinished() {
    if (!mounted || _isPaused || _isFinishing) return;
    if (_currentPage < _pageCount - 1) {
      _goToPage(_currentPage + 1);
    }
    // En el último folio no salimos solos: la persona decide con "Comenzar".
  }

  // ---------------------------------------------------------------------------
  // PAUSE / RESUME
  // ---------------------------------------------------------------------------

  void _pauseStory() {
    if (_isPaused || _isFinishing) return;
    _isPaused = true;
    _cancelAutoPlay();
    setState(() {});
  }

  void _resumeStory() {
    if (!_isPaused || _isFinishing) return;
    _isPaused = false;
    // Al soltar se reinicia el tiempo del folio para que no cambie de golpe.
    _startAutoPlay();
    setState(() {});
  }

  // ---------------------------------------------------------------------------
  // NAVIGATION
  // ---------------------------------------------------------------------------

  Future<void> _goToPage(int page) async {
    if (!mounted ||
        _isFinishing ||
        _isPageChanging ||
        page < 0 ||
        page >= _pageCount) {
      return;
    }
    _cancelAutoPlay();
    _isPageChanging = true;
    await _pageController.animateToPage(
      page,
      duration: AppMotion.of(context, const Duration(milliseconds: 420)),
      curve: Curves.easeOutCubic,
    );
    _isPageChanging = false;
    if (!mounted || _isFinishing) return;
    _startAutoPlay();
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) _goToPage(_currentPage - 1);
  }

  void _goToNextPage() {
    if (_currentPage < _pageCount - 1) {
      _goToPage(_currentPage + 1);
    } else {
      _finishWelcome();
    }
  }

  void _handleTap(TapUpDetails details) {
    if (!mounted || _isFinishing) return;
    final width = MediaQuery.sizeOf(context).width;
    final x = details.globalPosition.dx;
    if (x < width * 0.30) {
      _goToPreviousPage();
    } else if (x > width * 0.70) {
      _goToNextPage();
    }
    // Zona central: sin acción, para leer sin saltar por accidente.
  }

  void _onPageChanged(int index) {
    if (!mounted) return;
    setState(() => _currentPage = index);
    if (_isFinishing || _isPaused) return;
    _startAutoPlay();
  }

  Future<void> _finishWelcome() async {
    if (_isFinishing) return;
    _isFinishing = true;
    _cancelAutoPlay();
    final authController = ref.read(authControllerProvider);
    final targetRoute = authController.isAuthenticated
        ? '/dashboard'
        : '/login';
    if (!mounted) return;
    context.go(targetRoute);
  }

  @override
  void dispose() {
    _cancelAutoPlay();
    _pageController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pageCount - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: BrandInk.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: BrandInk.white,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPressStart: (_) => _pauseStory(),
          onLongPressEnd: (_) => _resumeStory(),
          onTapUp: _handleTap,
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stage = (constraints.maxHeight * 0.24).clamp(
                  120.0,
                  220.0,
                );
                return Column(
                  children: [
                    // ---------------------------------------------------
                    // MARCA Y SALTAR
                    // ---------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 6, 12, 0),
                      child: Row(
                        children: [
                          const BrandLockup(),
                          const SizedBox(width: 10),
                          const SecureBadge(),
                          const Spacer(),
                          TextButton(
                            onPressed: _finishWelcome,
                            style: TextButton.styleFrom(
                              foregroundColor: BrandInk.slate,
                              minimumSize: const Size(64, 48),
                            ),
                            child: Text(
                              'Saltar',
                              style: brandText(
                                size: 15,
                                weight: 600,
                                color: BrandInk.slate,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ---------------------------------------------------
                    // PROGRESO
                    // ---------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
                      child: Semantics(
                        label:
                            'Paso ${_currentPage + 1} de $_pageCount'
                            '${_isPaused ? ', en pausa' : ''}',
                        child: ExcludeSemantics(
                          child: Row(
                            children: [
                              for (var i = 0; i < _pageCount; i++) ...[
                                if (i > 0) const SizedBox(width: 6),
                                Expanded(
                                  child: _StorySegment(
                                    isCompleted: i < _currentPage,
                                    isCurrent: i == _currentPage,
                                    isPaused: _isPaused,
                                    duration: _screenDurations[i],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ---------------------------------------------------
                    // DOLARITO
                    // ---------------------------------------------------
                    // En la tercera pantalla Dolarito pasa al centro de la
                    // red de cooperativas, así que aquí se recoge.
                    AnimatedSize(
                      duration: AppMotion.of(
                        context,
                        const Duration(milliseconds: 380),
                      ),
                      curve: Curves.easeInOutCubic,
                      child: isLast
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: DolaritoStage(
                                pose: _poses[_currentPage],
                                // En la pantalla de seguridad Dolarito cede
                                // algo de espacio a las tarjetas.
                                size: _currentPage == 1 ? stage * 0.72 : stage,
                              ),
                            ),
                    ),

                    // ---------------------------------------------------
                    // PANTALLAS
                    // ---------------------------------------------------
                    Expanded(
                      // El borde inferior se desvanece: si el contenido no
                      // cabe (pantallas bajas o letra grande), se nota que
                      // sigue.
                      child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        // La red de cooperativas no se desplaza: sin
                        // desvanecido, para que "Tú" se vea completo.
                        shaderCallback: (bounds) => LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white,
                            Colors.white,
                            isLast ? Colors.white : Colors.transparent,
                          ],
                          stops: const [0, 0.92, 1],
                        ).createShader(bounds),
                        child: PageView(
                          controller: _pageController,
                          physics: const ClampingScrollPhysics(),
                          onPageChanged: _onPageChanged,
                          children: [
                            const WelcomeIdentityFolio(),
                            WelcomeTrustFolio(active: _currentPage == 1),
                            WelcomeCooperativesFolio(active: isLast),
                          ],
                        ),
                      ),
                    ),

                    // ---------------------------------------------------
                    // ACCIÓN PRINCIPAL
                    // ---------------------------------------------------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: BrandButton(
                        label: isLast ? 'Comenzar' : 'Continuar',
                        onPressed: _goToNextPage,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// SEGMENTO DE PROGRESO
// =============================================================================

/// Barra de progreso de una pantalla, estilo historias.
class _StorySegment extends StatefulWidget {
  const _StorySegment({
    required this.isCompleted,
    required this.isCurrent,
    required this.isPaused,
    required this.duration,
  });

  final bool isCompleted;
  final bool isCurrent;
  final bool isPaused;
  final Duration duration;

  @override
  State<_StorySegment> createState() => _StorySegmentState();
}

class _StorySegmentState extends State<_StorySegment>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _StorySegment oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(restart: widget.isCurrent && !oldWidget.isCurrent);
  }

  void _sync({bool restart = false}) {
    if (widget.isCompleted) {
      _controller.value = 1;
      return;
    }
    if (!widget.isCurrent) {
      _controller
        ..stop()
        ..value = 0;
      return;
    }
    if (restart) _controller.value = 0;
    if (widget.isPaused) {
      _controller.stop();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 5,
        child: ColoredBox(
          color: BrandInk.line,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _controller.value,
              child: const ColoredBox(color: BrandInk.green),
            ),
          ),
        ),
      ),
    );
  }
}
