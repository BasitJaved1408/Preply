import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/alarm_service.dart';
import '../services/storage_service.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _apiKeyCtrl = TextEditingController();
  String _ringtone = StorageService.selectedRingtone;
  int _snoozeMins = StorageService.snoozeMinutes;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _loadApiKey();
  }

  Future<void> _loadApiKey() async {
    final saved = await StorageService.getGeminiApiKey();
    if (saved != null && mounted) {
      _apiKeyCtrl.text = saved;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Appearance
          const Text('Appearance',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
            ],
            selected: {themeProvider.themeMode},
            onSelectionChanged: (s) => themeProvider.setThemeMode(s.first),
          ),

          const Divider(height: 32),

          // Alarm Settings
          const Text('Alarm Preferences',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _ringtone,
            decoration: const InputDecoration(labelText: 'Alarm Ringtone'),
            items: const [
              DropdownMenuItem(
                value: 'assets/sounds/alarm_classic.mp3',
                child: Text('Classic Loud Alarm'),
              ),
              DropdownMenuItem(
                value: 'assets/sounds/alarm_urgent.mp3',
                child: Text('Urgent Pulse Siren'),
              ),
              DropdownMenuItem(
                value: 'assets/sounds/alarm_chime.mp3',
                child: Text('Bright Morning Chime'),
              ),
            ],
            onChanged: (val) async {
              if (val == null) return;
              setState(() => _ringtone = val);
              await StorageService.setSelectedRingtone(val);
              await AlarmService.rescheduleAllActiveAlarms();
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _snoozeMins,
            decoration: const InputDecoration(labelText: 'Snooze Duration'),
            items: const [
              DropdownMenuItem(value: 5, child: Text('5 minutes')),
              DropdownMenuItem(value: 10, child: Text('10 minutes')),
              DropdownMenuItem(value: 15, child: Text('15 minutes')),
            ],
            onChanged: (val) async {
              if (val == null) return;
              setState(() => _snoozeMins = val);
              await StorageService.setSnoozeMinutes(val);
            },
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              await AlarmService.triggerTestAlarm();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Test alarm firing in 3 seconds!'),
                ),
              );
            },
            icon: const Icon(Icons.alarm_on),
            label: const Text('Test Alarm Right Now (3s)'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const OnboardingScreen()),
              );
            },
            icon: const Icon(Icons.verified_user_outlined),
            label: const Text('Check Android Alarm Permissions'),
          ),

          const Divider(height: 32),

          // Gemini API Key
          const Text('Peachy AI (Gemini API Key)',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          TextField(
            controller: _apiKeyCtrl,
            obscureText: _obscureKey,
            decoration: InputDecoration(
              labelText: 'Paste Gemini API Key',
              suffixIcon: IconButton(
                icon: Icon(
                    _obscureKey ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscureKey = !_obscureKey),
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () async {
              await StorageService.saveGeminiApiKey(_apiKeyCtrl.text);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Gemini API key saved securely!')),
              );
            },
            child: const Text('Save API Key'),
          ),
        ],
      ),
    );
  }
}
