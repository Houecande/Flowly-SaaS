import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme.dart';
import 'core/page_transitions.dart';
import 'core/providers.dart';
import 'pages/splash_screen.dart';
import 'landing_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/project_page.dart';
import 'pages/settings_page.dart';
import 'pages/profile_page.dart';
import 'pages/tasks_page.dart';
import 'pages/team_page.dart';
import 'pages/time_tracking_page.dart';
import 'pages/task_detail_page.dart';
import 'pages/client_portal_page.dart';

// Import the generated localizations (assuming it will be generated)
// If not yet generated, we might need a placeholder or just wait for build.
// For now, I'll add the imports but note they might fail until gen-l10n runs.
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://rkzwxtjfgftsfiisjcit.supabase.co',
    anonKey: 'sb_publishable_sI0TD3ioWB1S5aF-7_uE_A_-BiSQtT3',
  );
  runApp(const ProviderScope(child: FlowlyApp()));
}

class FlowlyApp extends ConsumerWidget {
  const FlowlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Flowly',
      debugShowCheckedModeBanner: false,
      theme: FlowlyTheme.lightTheme, // Assuming we add a light theme
      darkTheme: FlowlyTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: const [
        // AppLocalizations.delegate, // Will be available after gen-l10n
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr'),
        Locale('en'),
      ],
      home: const SplashScreen(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/landing':
            return FadeRoute(page: const LandingPage());
          case '/login':
            return SlideUpRoute(page: const LoginPage());
          case '/register':
            return SlideUpRoute(page: const RegisterPage());
          case '/dashboard':
            return FadeRoute(page: const DashboardPage());
          case '/settings':
            return SlideUpRoute(page: const SettingsPage());
          case '/profile':
            return SlideUpRoute(page: const ProfilePage());
          case '/tasks':
            return SlideUpRoute(page: const TasksPage());
          case '/team':
            return SlideUpRoute(page: const TeamPage());
          case '/time-tracking':
            return SlideUpRoute(page: const TimeTrackingPage());
          case '/task-detail':
            final task = settings.arguments as Map<String, dynamic>;
            return SlideUpRoute(page: TaskDetailPage(task: task));
          case '/client-portal':
            final project = settings.arguments as Map<String, dynamic>;
            return SlideUpRoute(page: ClientPortalPage(project: project));
          case '/project':
            final project = settings.arguments
              as Map<String, dynamic>;
            return SlideUpRoute(
              page: ProjectPage(project: project));
          default:
            return FadeRoute(page: const SplashScreen());
        }
      },
    );
  }
}