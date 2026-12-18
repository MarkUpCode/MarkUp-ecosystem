import 'package:flutter/material.dart';

import '../../../shared/widgets/app_animated.dart';
import '../../welcome/presentation/widgets/cooperative_network.dart';

/// Pestaña de Cooperativas: la misma red animada de la bienvenida, con
/// Dolarito uniendo tu solicitud con las cooperativas aliadas.
class CooperativesPage extends StatelessWidget {
  const CooperativesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    final header = Column(
      children: [
        AppFadeSlideIn(
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Varias cooperativas.\n'),
                TextSpan(
                  text: 'Una sola plataforma.',
                  style: TextStyle(color: scheme.primary),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AppFadeSlideIn(
          index: 1,
          child: Text(
            'Envías tu solicitud una vez. Dolarito la lleva a todas las '
            'cooperativas aliadas y tú eliges la mejor oferta.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // En pantallas bajas todo se desplaza y la red conserva su alto.
            if (constraints.maxHeight < 560) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  children: [
                    header,
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 400,
                      child: CooperativeNetwork(dark: dark),
                    ),
                  ],
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Column(
                children: [
                  header,
                  const SizedBox(height: 12),
                  Expanded(child: CooperativeNetwork(dark: dark)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
