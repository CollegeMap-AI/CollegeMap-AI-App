import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'route_names.dart';
import '../../features/welcome/presentation/welcome_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/classes/presentation/classes_screen.dart';
import '../../features/classes/presentation/class_detail_screen.dart';
import '../../features/classes/presentation/study_plan_detail_screen.dart';
import '../../features/ec_discovery/presentation/ec_discovery_screen.dart';
import '../../features/roadmap/presentation/roadmap_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.welcome,
    debugLogDiagnostics: true,
    routes: [
      // Welcome/Landing page
      GoRoute(
        path: RouteNames.welcome,
        name: RouteNames.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      
      // Authentication
      GoRoute(
        path: RouteNames.auth,
        name: RouteNames.auth,
        builder: (context, state) => AuthScreen(
          mode: state.uri.queryParameters['mode'],
        ),
      ),
      
      // Onboarding flow
      GoRoute(
        path: RouteNames.onboarding,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      
      // Main app with bottom navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffold(navigationShell: navigationShell);
        },
        branches: [
          // Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.dashboard,
                name: RouteNames.dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          
          // Classes
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.classes,
                name: RouteNames.classes,
                builder: (context, state) => const ClassesScreen(),
              ),
              GoRoute(
                path: RouteNames.classDetail,
                name: RouteNames.classDetail,
                builder: (context, state) {
                  final classId = state.pathParameters['id'] ?? 'sample';
                  final classInfo = state.extra as Map<String, dynamic>? ?? {
                    'name': 'Sample Class',
                    'teacher': 'Teacher',
                  };
                  return ClassDetailScreen(classId: classId, classInfo: classInfo);
                },
              ),
              GoRoute(
                path: RouteNames.studyPlan,
                name: RouteNames.studyPlan,
                builder: (context, state) {
                  final classId = state.pathParameters['id'] ?? 'sample';
                  final plan = state.extra as Map<String, dynamic>? ?? {
                    'title': 'Sample Plan',
                    'subject': 'Sample Subject',
                    'dueDate': 'TBD',
                  };
                  return StudyPlanDetailScreen(planId: classId, plan: plan);
                },
              ),
            ],
          ),
          
          // EC Discovery
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.ecDiscovery,
                name: RouteNames.ecDiscovery,
                builder: (context, state) => const EcDiscoveryScreen(),
              ),
            ],
          ),
          
          // Roadmap
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.roadmap,
                name: RouteNames.roadmap,
                builder: (context, state) => const RoadmapScreen(),
              ),
            ],
          ),
          
          // Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.profile,
                name: RouteNames.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64),
            const SizedBox(height: 16),
            Text('Page not found: ${state.matchedLocation}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(RouteNames.welcome),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}


// Main app scaffold with bottom navigation
class MainScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainScaffold({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: navigationShell.currentIndex,
        onTap: navigationShell.goBranch,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            activeIcon: Icon(Icons.book),
            label: 'Classes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Opportunities',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Roadmap',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
