import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/chat_provider.dart';
import 'providers/planner_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/alarm_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize local Hive database & settings
  await StorageService.init();

  // 2. Initialize native Android full-screen alarm engine
  await AlarmService.init();

  // 3. Re-sync all active alarms (ensures alarms survive reboots/updates)
  await AlarmService.rescheduleAllActiveAlarms();

  runApp(const PreplyApp());
}

class PreplyApp extends StatelessWidget {
  const PreplyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => PlannerProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Preply',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: StorageService.hasCompletedOnboarding
                ? const HomeShell()
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}
