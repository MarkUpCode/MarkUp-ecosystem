import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/screens/activation_page.dart';
import '../../features/auth/presentation/screens/complete_registration_page.dart';
import '../../features/auth/presentation/screens/forgot_password_page.dart';
import '../../features/auth/presentation/screens/login_page.dart';
import '../../features/auth/presentation/screens/investment_registration_page.dart';
import '../../features/auth/presentation/screens/pending_activation_page.dart';
import '../../features/auth/presentation/screens/register_page.dart';
import '../../features/auth/presentation/screens/registration_verification_page.dart';
import '../../features/auth/presentation/screens/reset_password_page.dart';
import '../../features/auth/presentation/screens/splash_page.dart';
import '../../features/cooperative/presentation/cooperatives_page.dart';
import '../../features/credit/presentation/credit_simulator_page.dart';
import '../../features/credit/presentation/credit_bureau_page.dart';
import '../../features/credit/presentation/investment_simulator_page.dart';
import '../../features/credit/presentation/request_credit_page.dart';
import '../../features/credit/data/models/credit_enums.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/requests/presentation/requests_page.dart';
import '../../features/welcome/presentation/welcome_page.dart';
import '../../core/motion/app_page_transitions.dart';
import '../shell/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authController = ref.read(authControllerProvider);
  debugPrint('[BOOT] Creating router');

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authController,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isPublicRoute = <String>{
        '/splash',
        '/welcome',
        '/login',
        '/register',
        '/register-investment',
        '/activate',
        '/complete-registration',
        '/verify-registration',
        '/forgot-password',
        '/reset-password',
        '/simulate-credit',
        '/simulate-investment',
      }.contains(location);

      if (authController.isBootstrapping) {
        return location == '/splash' ? null : '/splash';
      }

      if (location == '/splash') {
        return '/welcome';
      }

      if (!authController.isAuthenticated) {
        return isPublicRoute ? null : '/login';
      }

      if (authController.requiresActivation) {
        return location == '/pending-activation' || isPublicRoute
            ? null
            : '/pending-activation';
      }

      if (location == '/login' ||
          location == '/register' ||
          location == '/splash' ||
          location == '/pending-activation') {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      // Pantallas raíz del flujo público: fundido (sin jerarquía).
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) =>
            fadeThroughPage(state: state, child: const SplashPage()),
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (context, state) =>
            fadeThroughPage(state: state, child: const WelcomePage()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            fadeThroughPage(state: state, child: const LoginPage()),
      ),
      // Pantallas que avanzan dentro de un flujo: deslizamiento lateral.
      GoRoute(
        path: '/simulate-credit',
        pageBuilder: (context, state) =>
            slidePage(state: state, child: const CreditSimulatorPage()),
      ),
      GoRoute(
        path: '/simulate-investment',
        pageBuilder: (context, state) =>
            slidePage(state: state, child: const InvestmentSimulatorPage()),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) =>
            slidePage(state: state, child: const RegisterPage()),
      ),
      GoRoute(
        path: '/register-investment',
        pageBuilder: (context, state) =>
            slidePage(state: state, child: const InvestmentRegistrationPage()),
      ),
      GoRoute(
        path: '/activate',
        pageBuilder: (context, state) => slidePage(
          state: state,
          child: ActivationPage(token: state.uri.queryParameters['token']),
        ),
      ),
      GoRoute(
        path: '/complete-registration',
        pageBuilder: (context, state) => slidePage(
          state: state,
          child: CompleteRegistrationPage(
            email: state.uri.queryParameters['email'],
          ),
        ),
      ),
      GoRoute(
        path: '/verify-registration',
        pageBuilder: (context, state) => slidePage(
          state: state,
          child: RegistrationVerificationPage(
            email: state.uri.queryParameters['email'],
            isInvestmentRegistration:
                state.uri.queryParameters['flow'] == 'investment',
          ),
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (context, state) =>
            slidePage(state: state, child: const ForgotPasswordPage()),
      ),
      GoRoute(
        path: '/reset-password',
        pageBuilder: (context, state) {
          final email = state.uri.queryParameters['email'];
          return slidePage(
            state: state,
            child: email == null || email.isEmpty
                ? const ForgotPasswordPage()
                : ResetPasswordPage(email: email),
          );
        },
      ),
      GoRoute(
        path: '/pending-activation',
        pageBuilder: (context, state) => slidePage(
          state: state,
          child: PendingActivationPage(
            email: state.uri.queryParameters['email'],
            message: state.uri.queryParameters['message'],
          ),
        ),
      ),
      GoRoute(
        path: '/credit-bureau',
        pageBuilder: (context, state) =>
            slidePage(state: state, child: const CreditBureauPage()),
      ),
      // Formularios largos: suben como una hoja sobre la pantalla actual.
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            modalPage(state: state, child: const OnboardingPage()),
      ),
      GoRoute(
        path: '/guarantor-onboarding',
        pageBuilder: (context, state) => modalPage(
          state: state,
          child: OnboardingPage(
            isGuarantor: true,
            solicitudId: int.tryParse(
              state.uri.queryParameters['solicitudId'] ?? '',
            ),
            cooperativaId: int.tryParse(
              state.uri.queryParameters['cooperativaId'] ?? '',
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/request-credit',
        pageBuilder: (context, state) {
          final extra = state.extra is Map
              ? state.extra! as Map
              : const <String, dynamic>{};
          final category = switch (extra['creditCategory']) {
            'CONSUMO' => CreditType.consumo,
            'MICROCREDITO' => CreditType.microcredito,
            _ => null,
          };
          return modalPage(
            state: state,
            child: RequestCreditPage(
              initialAmount: (extra['amount'] as num?)?.toDouble(),
              initialTermMonths: (extra['termMonths'] as num?)?.toInt(),
              initialCreditType: category,
            ),
          );
        },
      ),
      // Pestañas de la barra inferior: fundido entre secciones hermanas.
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) =>
                fadeThroughPage(state: state, child: const DashboardPage()),
          ),
          GoRoute(
            path: '/requests',
            pageBuilder: (context, state) {
              final extra = state.extra is Map
                  ? state.extra! as Map
                  : const <String, dynamic>{};
              return fadeThroughPage(
                state: state,
                child: RequestsPage(
                  initialCreditId: (extra['creditId'] as num?)?.toInt(),
                  initialInvestmentId: (extra['investmentId'] as num?)?.toInt(),
                ),
              );
            },
          ),
          GoRoute(
            path: '/cooperatives',
            pageBuilder: (context, state) =>
                fadeThroughPage(state: state, child: const CooperativesPage()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                fadeThroughPage(state: state, child: const ProfilePage()),
          ),
          GoRoute(
            path: '/notifications',
            pageBuilder: (context, state) =>
                slidePage(state: state, child: const NotificationsPage()),
          ),
        ],
      ),
    ],
  );
});
