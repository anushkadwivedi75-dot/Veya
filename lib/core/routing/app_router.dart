import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/test_models.dart';
import '../../data/providers/veya_providers.dart';
import '../../data/repositories/demo_data.dart';
import '../../features/assistant/assistant_screen.dart';
import '../../features/authentication/auth_screens.dart';
import '../../features/authentication/welcome_screen.dart';
import '../../features/health_library/health_library_screen.dart';
import '../../features/health_passport/health_passport_screen.dart';
import '../../features/health_passport/my_health_hub_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/insights/insights_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/pcos/pcos_companion_screen.dart';
import '../../features/perimenopause/perimenopause_companion_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/scanner/scanner_screen.dart';
import '../../features/testing/test_history_screen.dart';
import '../../features/testing/test_result_screen.dart';
import '../../features/testing/testing_screen.dart';
import '../widgets/veya_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final isAuth = ref.read(sessionProvider).isAuthenticated;
  final onboardingDone = ref.read(sessionProvider).profile.onboardingCompleted;

  return GoRouter(
    initialLocation: isAuth
        ? (onboardingDone ? '/home' : '/onboarding')
        : '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Persistent 5-Tab Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            VeyaShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/test',
                builder: (context, state) => const TestingScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                builder: (context, state) => const InsightsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/learn',
                builder: (context, state) => const HealthLibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/health',
                builder: (context, state) => const MyHealthHubScreen(),
              ),
            ],
          ),
        ],
      ),

      // Feature & Detail Routes
      GoRoute(
        path: '/scanner/:testTypeId',
        pageBuilder: (context, state) => _fadeSlidePage(
          state,
          ScannerScreen(
            testTypeId: state.pathParameters['testTypeId'] ?? 'test-pcos-panel',
          ),
        ),
      ),
      GoRoute(
        path: '/test-result',
        pageBuilder: (context, state) {
          final record = state.extra as TestRecord? ??
              DemoData.initialTestRecords().first;
          return _fadeSlidePage(state, TestResultScreen(record: record));
        },
      ),
      GoRoute(
        path: '/test-history',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const TestHistoryScreen()),
      ),
      GoRoute(
        path: '/pcos',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const PcosCompanionScreen()),
      ),
      GoRoute(
        path: '/perimenopause',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const PerimenopauseCompanionScreen()),
      ),
      GoRoute(
        path: '/reports',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const ReportsScreen()),
      ),
      GoRoute(
        path: '/assistant',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const AssistantScreen()),
      ),
      GoRoute(
        path: '/article/:id',
        pageBuilder: (context, state) => _fadeSlidePage(
          state,
          ArticleDetailScreen(
            articleId: state.pathParameters['id'] ?? 'art-1',
          ),
        ),
      ),
      GoRoute(
        path: '/passport',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const HealthPassportScreen()),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) =>
            _fadeSlidePage(state, const ProfileScreen()),
      ),
    ],
  );
});

CustomTransitionPage<void> _fadeSlidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.03, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
