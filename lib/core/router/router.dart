import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../core/widgets/loading_screen.dart';
import '../../features/auth/providers/auth_provider.dart';

// ── Route names ───────────────────────────────────────────────────────────────
// Using constants avoids typos when navigating: context.goNamed(Routes.login)
class Routes {
  static const login = 'login';
  static const register = 'register';
  static const studentHome = 'student-home';
  static const teacherHome = 'teacher-home';
  static const loading = 'loading';
}

// ── Route paths ───────────────────────────────────────────────────────────────
class RoutePaths {
  static const login = '/login';
  static const register = '/register';
  static const studentHome = '/student';
  static const teacherHome = '/teacher';
  static const loading = '/loading';
}

// ── Router provider ───────────────────────────────────────────────────────────
final routerProvider = Provider<GoRouter>((ref) {
  // The router re-evaluates its redirect whenever auth state changes.
  // We use a listenable built from the authStateProvider stream.
  final authNotifier = _AuthChangeNotifier(ref);

  return GoRouter(
    initialLocation: RoutePaths.loading,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final profile = ref.read(currentProfileProvider);

      final isLoading = authState.isLoading || profile.isLoading;
      final isSignedIn = ref.read(currentUserProvider) != null;
      final onAuthRoute = state.matchedLocation == RoutePaths.login ||
          state.matchedLocation == RoutePaths.register;

      // Still waiting on auth or profile — show loading screen
      if (isLoading) return RoutePaths.loading;

      // Not signed in — send to login unless already there
      if (!isSignedIn) {
        return onAuthRoute ? null : RoutePaths.login;
      }

      // Signed in but no profile yet (e.g. first launch before DB trigger runs)
      final role = profile.value?['role'] as String?;
      if (role == null) return RoutePaths.loading;

      // Already on an auth screen but now signed in — route by role
      if (onAuthRoute || state.matchedLocation == RoutePaths.loading) {
        return role == 'teacher' || role == 'admin'
            ? RoutePaths.teacherHome
            : RoutePaths.studentHome;
      }

      // No redirect needed
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.loading,
        name: Routes.loading,
        builder: (_, __) => const LoadingScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: Routes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: Routes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.studentHome,
        name: Routes.studentHome,
        // Placeholder — replaced in Phase 2 with the ACT list screen
        builder: (_, __) => const _PlaceholderScreen(title: 'Student home'),
      ),
      GoRoute(
        path: RoutePaths.teacherHome,
        name: Routes.teacherHome,
        // Placeholder — replaced in Phase 3 with the teacher dashboard
        builder: (_, __) => const _PlaceholderScreen(title: 'Teacher home'),
      ),
    ],
  );
});

// ── Auth change notifier ──────────────────────────────────────────────────────
// go_router calls refresh on this whenever auth or profile state changes,
// which triggers the redirect function to re-evaluate.
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier(Ref ref) {
    ref.listen(authStateProvider, (_, __) => notifyListeners());
    ref.listen(currentProfileProvider, (_, __) => notifyListeners());
  }
}

// ── Placeholder screen ────────────────────────────────────────────────────────
// Temporary scaffold for routes we haven't built yet.
// Delete each one as the real screen is built in Phase 2 / 3.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}