import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/motion/app_motion.dart';
import '../../../welcome/presentation/widgets/welcome_kit.dart';
import '../auth_controller.dart';

/// Splash en blanco: Dolarito espera dentro de su círculo mientras el aro
/// verde gira como indicador de carga.
class SplashPage extends ConsumerWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrapError = ref.watch(
      authControllerProvider.select((auth) => auth.bootstrapErrorMessage),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: BrandInk.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: BrandInk.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stage = (constraints.maxHeight * 0.30).clamp(160.0, 260.0);
              return Column(
                children: [
                  const Spacer(flex: 3),
                  DolaritoStage(
                    pose: DolaritoPose.waiting,
                    size: stage,
                    spinning: bootstrapError == null,
                  ),
                  const SizedBox(height: 28),
                  const BrandLockup(iconSize: 40, textSize: 26),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Crédito con cooperativas de ahorro y crédito,\n'
                      'en un solo lugar',
                      textAlign: TextAlign.center,
                      style: brandText(
                        size: 15,
                        color: BrandInk.slate,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 32),
                    child: AnimatedSwitcher(
                      duration: AppMotion.of(context, AppMotion.medium),
                      switchInCurve: AppMotion.enter,
                      switchOutCurve: AppMotion.exit,
                      child: bootstrapError == null
                          ? const _SecureConnectionStatus(
                              key: ValueKey('splash-status'),
                            )
                          : _BootstrapError(
                              key: const ValueKey('splash-error'),
                              message: bootstrapError,
                              onRetry: () => ref
                                  .read(authControllerProvider)
                                  .retryBootstrap(),
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SecureConnectionStatus extends StatelessWidget {
  const _SecureConnectionStatus({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Iniciando conexión segura',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: BrandInk.sky,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_rounded, size: 16, color: BrandInk.navy),
              const SizedBox(width: 8),
              Text(
                'Conexión segura',
                style: brandText(size: 13.5, weight: 600, color: BrandInk.navy),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BootstrapError extends StatelessWidget {
  const _BootstrapError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 8),
        decoration: BoxDecoration(
          color: BrandInk.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BrandInk.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x140F3A7D),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    color: Color(0xFFDC2626),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: brandText(
                      size: 14,
                      color: BrandInk.ink,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'Reintentar',
                  style: brandText(size: 14, weight: 700, color: BrandInk.navy),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: BrandInk.navy,
                  minimumSize: const Size(48, 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
