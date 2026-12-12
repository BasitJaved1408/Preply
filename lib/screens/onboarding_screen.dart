import 'package:flutter/material.dart';
import '../services/permission_service.dart';
import '../services/storage_service.dart';
import '../widgets/peachy_avatar.dart';
import 'home_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Map<String, bool> _status = {
    'notifications': false,
    'exactAlarm': false,
    'battery': false,
    'overlay': false,
  };

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    final map = await PermissionService.checkAllPermissions();
    if (mounted) setState(() => _status = map);
  }

  Future<void> _finishOnboarding() async {
    await StorageService.setOnboardingCompleted(true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Center(child: PeachyAvatar(size: 88)),
              const SizedBox(height: 16),
              Text(
                'Welcome to Preply!',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(
                'Preply uses real full-screen alarms so you never miss a quiz, assignment, or gym session—even when your phone is locked.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.75),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    _PermissionTile(
                      title: 'Notifications',
                      subtitle: 'Show alarm alerts & lock-screen banners',
                      icon: Icons.notifications_active_outlined,
                      granted: _status['notifications'] ?? false,
                      onTap: () async {
                        await PermissionService.requestNotifications();
                        await _refreshStatus();
                      },
                    ),
                    _PermissionTile(
                      title: 'Exact Alarms',
                      subtitle: 'Ring at the exact scheduled minute',
                      icon: Icons.alarm_on_outlined,
                      granted: _status['exactAlarm'] ?? false,
                      onTap: () async {
                        await PermissionService.requestExactAlarm();
                        await _refreshStatus();
                      },
                    ),
                    _PermissionTile(
                      title: 'Full-Screen Popups',
                      subtitle: 'Wake screen & open alarm over lock screen',
                      icon: Icons.fullscreen_outlined,
                      granted: _status['overlay'] ?? false,
                      onTap: () async {
                        await PermissionService.requestOverlayPermission();
                        await _refreshStatus();
                      },
                    ),
                    _PermissionTile(
                      title: 'Unrestricted Battery',
                      subtitle: 'Prevent Android from sleeping your alarms',
                      icon: Icons.battery_charging_full_outlined,
                      granted: _status['battery'] ?? false,
                      onTap: () async {
                        await PermissionService.requestBatteryOptimization();
                        await _refreshStatus();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  await PermissionService.requestAllSequentially();
                  await _refreshStatus();
                },
                child: const Text('Grant All Permissions'),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _finishOnboarding,
                child: const Text('Continue to Preply'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool granted;
  final VoidCallback onTap;

  const _PermissionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.granted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: granted
            ? const Icon(Icons.check_circle, color: Colors.green)
            : TextButton(onPressed: onTap, child: const Text('Allow')),
      ),
    );
  }
}
