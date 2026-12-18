import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/widgets/cooperative_logo_marquee.dart';
import '../../../core/motion/app_motion.dart';
import '../../../shared/widgets/app_animated.dart';
import '../../../shared/widgets/app_skeleton.dart';
import '../../onboarding/presentation/onboarding_welcome_experience.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../investment/providers/investment_providers.dart';
import 'sections/dashboard_exploration_sections.dart';

const _navy = Color(0xFF142B4A);
const _muted = Color(0xFF718096);
const _dashboardWelcomeMessages = [
  '¡Qué gusto tenerte de vuelta!',
  '¡Volviste! Dolarito ya te guardó sitio.',
  'Tus metas financieras preguntaban por ti.',
  '¡Qué bueno verte! Vamos paso a paso.',
  'Dolarito dice: hoy pinta bien para avanzar.',
];

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final profile = ref.watch(clientProfileProvider);
    final requests = ref.watch(dashboardCreditRequestsProvider);
    final investments = ref.watch(investmentRequestsProvider);
    final onboarding = ref.watch(dashboardOnboardingStatusProvider);
    final welcomeDismissed = ref.watch(onboardingWelcomeDismissedProvider);
    final firstWelcome = ref.watch(onboardingWelcomeIsFirstProvider);
    final profileComplete = onboarding.valueOrNull?.formularioCompleto == true;
    final profileProgress = onboarding.valueOrNull == null
        ? null
        : (profileComplete ? 1.0 : 0.7);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF7F9FC),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(clientProfileProvider);
                ref.invalidate(dashboardCreditRequestsProvider);
                ref.invalidate(investmentRequestsProvider);
                ref.invalidate(dashboardOnboardingStatusProvider);
                await auth.refreshOnboardingState();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 22),
                children: [
                  const SizedBox(height: 7),
                  const CooperativeLogoMarquee(
                    height: 62,
                    logoSize: 126,
                    gap: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        profile.when(
                          data: (data) => _DashboardGreeting(
                            name: data.firstName?.trim().isNotEmpty == true
                                ? data.firstName!.trim()
                                : 'cliente',
                            profileProgress: profileProgress,
                          ),
                          loading: () => _DashboardGreeting(
                            name: 'cliente',
                            profileProgress: profileProgress,
                          ),
                          error: (_, _) => _DashboardGreeting(
                            name: 'cliente',
                            profileProgress: profileProgress,
                          ),
                        ),
                        const SizedBox(height: 7),
                        if (onboarding.valueOrNull?.formularioCompleto ==
                            false) ...[
                          const SizedBox(height: 13),
                          OnboardingWelcomeExperience(
                            isFirstWelcome: firstWelcome,
                            showSpotlight: !welcomeDismissed,
                            onDismiss: () =>
                                ref
                                        .read(
                                          onboardingWelcomeDismissedProvider
                                              .notifier,
                                        )
                                        .state =
                                    true,
                            onCompleteProfile: () {
                              ref
                                      .read(
                                        onboardingWelcomeDismissedProvider
                                            .notifier,
                                      )
                                      .state =
                                  true;
                              context.push('/onboarding');
                            },
                          ),
                        ],
                        const SizedBox(height: 20),
                        DashboardApplicationsSection(
                          creditRequests: requests,
                          investmentRequests: investments,
                          profileComplete: profileComplete,
                          onRequestCredit: () =>
                              context.push('/request-credit'),
                          onRequestInvestment: () =>
                              context.push('/simulate-investment'),
                          onCreditDetails: (request) => context.push(
                            '/requests',
                            extra: {'creditId': request.solicitudId},
                          ),
                          onInvestmentDetails: (request) => context.push(
                            '/requests',
                            extra: {'investmentId': request.id},
                          ),
                          onRetryCredits: () =>
                              ref.invalidate(dashboardCreditRequestsProvider),
                          onRetryInvestments: () =>
                              ref.invalidate(investmentRequestsProvider),
                        ),
                        const SizedBox(height: 21),
                        const QuickActionsGrid(),
                        const SizedBox(height: 22),
                        AppFadeSwitcher(
                          child: requests.when(
                            data: (items) => RecentCreditActivity(
                              key: const ValueKey('activity-data'),
                              requests: items,
                              onViewAll: () => context.go('/requests'),
                              onOpenRequest: (_) => context.go('/requests'),
                            ),
                            loading: () => const _ActivityLoadingState(
                              key: ValueKey('activity-loading'),
                            ),
                            error: (_, _) => const SizedBox.shrink(
                              key: ValueKey('activity-error'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardGreeting extends StatelessWidget {
  const _DashboardGreeting({required this.name, required this.profileProgress});

  final String name;
  final double? profileProgress;

  @override
  Widget build(BuildContext context) {
    final welcomeMessage =
        _dashboardWelcomeMessages[DateTime.now().day %
            _dashboardWelcomeMessages.length];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _WavingDolarito(
          child: Image.asset(
            'assets/images/dolarito/dolarito_greeting.png',
            width: 48,
            height: 48,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '¡Hola, $name!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 17,
                  letterSpacing: -.3,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 11,
                    color: Color(0xFF16A995),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      welcomeMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text(
                    'Perfil',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(child: _AnimatedProfileBar(value: profileProgress)),
                  const SizedBox(width: 7),
                  if (profileProgress == 1)
                    const _CheckPop(
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: Color(0xFF16845B),
                      ),
                    ),
                  if (profileProgress == 1) const SizedBox(width: 3),
                  Text(
                    profileProgress == null
                        ? '…'
                        : '${(profileProgress! * 100).round()}%',
                    style: TextStyle(
                      color: profileProgress == 1
                          ? const Color(0xFF16845B)
                          : _navy,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dolarito saluda al entrar: un pequeño balanceo que se calma.
class _WavingDolarito extends StatelessWidget {
  const _WavingDolarito({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      builder: (context, t, child) {
        // Oscilación amortiguada: tres vaivenes que se apagan.
        final angle = math.sin(t * math.pi * 6) * 0.14 * (1 - t);
        return Transform.rotate(
          angle: angle,
          alignment: Alignment.bottomCenter,
          child: Transform.scale(
            scale: 0.85 + 0.15 * Curves.easeOutBack.transform(t.clamp(0, 1)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Barra de perfil: se llena desde cero al entrar y un brillo la recorre.
class _AnimatedProfileBar extends StatelessWidget {
  const _AnimatedProfileBar({required this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    const track = Color(0xFFE5ECEF);
    final done = value == 1;
    final fill = done ? const Color(0xFF16845B) : const Color(0xFF16A995);
    if (value == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: const LinearProgressIndicator(
          minHeight: 5,
          backgroundColor: track,
          valueColor: AlwaysStoppedAnimation(Color(0xFF16A995)),
        ),
      );
    }
    final reduced = AppMotion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1 : 0, end: 1),
      duration: Duration(milliseconds: reduced ? 0 : 1900),
      builder: (context, t, _) {
        final grow = Curves.easeOutCubic.transform((t / 0.6).clamp(0.0, 1.0));
        final shine = ((t - 0.55) / 0.45).clamp(0.0, 1.0);
        return ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 5,
            child: Stack(
              children: [
                const Positioned.fill(child: ColoredBox(color: track)),
                FractionallySizedBox(
                  widthFactor: value! * grow,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [fill, Color.lerp(fill, Colors.white, 0.3)!],
                      ),
                    ),
                    child: shine > 0 && shine < 1
                        ? LayoutBuilder(
                            builder: (context, c) => Stack(
                              children: [
                                Positioned(
                                  left: -40 + (c.maxWidth + 40) * shine,
                                  top: 0,
                                  bottom: 0,
                                  width: 40,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withValues(alpha: 0),
                                          Colors.white.withValues(alpha: 0.7),
                                          Colors.white.withValues(alpha: 0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// El check del perfil completo aparece con rebote cuando la barra llega.
class _CheckPop extends StatelessWidget {
  const _CheckPop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      curve: const Interval(0.7, 1, curve: Curves.easeOutBack),
      builder: (context, t, child) =>
          Transform.scale(scale: t.clamp(0.0, 1.3), child: child),
      child: child,
    );
  }
}

class _ActivityLoadingState extends StatelessWidget {
  const _ActivityLoadingState({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Tu actividad reciente',
        style: TextStyle(
          color: _navy,
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 10),
      const AppShimmer(child: AppSkeletonCard(height: 82)),
    ],
  );
}
