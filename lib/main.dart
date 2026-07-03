import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'logic/journal_cubit.dart';
import 'logic/scan_cubit.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  // 1. Initialize Flutter Bindings
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Supabase
  // ⚠️  Replace with your actual Supabase project URL and anon key
  // Found at: https://supabase.com/dashboard → Project Settings → API
  await Supabase.initialize(
    url: 'https://ayivfyigknefvwslgkpm.supabase.co',
    anonKey: 'sb_publishable_1g4LNDn-5CAam5n-2kIOLw_jw5fr0xL',
  );

  // 3. Lock to Portrait Mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 4. Status Bar Styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // 5. Initialize Services
  final dbService = DatabaseService();
  final notificationService = NotificationService();
  await notificationService.init();
  // FIX: re-establish any reminders the user had toggled on, since
  // AlarmManager clears pending alarms on device reboot and this app
  // has no native boot receiver. Self-heals on next app launch.
  await notificationService.rescheduleFromPreferences();

  runApp(
    MultiBlocProvider(
      providers: [
        Provider<DatabaseService>.value(value: dbService),
        Provider<NotificationService>.value(value: notificationService),
        BlocProvider<JournalCubit>(
          create: (context) => JournalCubit(dbService)..loadJournal(),
        ),
        BlocProvider<ScanCubit>(
          create: (context) => ScanCubit()..initModel(),
        ),
      ],
      child: const PlantCareApp(),
    ),
  );
}

class PlantCareApp extends StatelessWidget {
  const PlantCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlantCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}

/// Decides whether to show LoginScreen or HomeScreen based on auth state.
/// Wraps the SplashScreen for the initial load — once auth is resolved,
/// it routes automatically without showing the splash again.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    // Show splash for 2.5 seconds, then hand off to auth state
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) return const SplashScreen();

    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
    );
  }
}