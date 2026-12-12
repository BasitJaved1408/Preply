import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/alarm_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/peachy_avatar.dart';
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
  void dispose() {
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Appearance
          const Text('Appearance (Calm Focus)',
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

          // Cleo Mascot Body Color
          const Text('Cleo Mascot Body Color',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          Text(
            'Pure White by default—tap any color to customize Cleo.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const CleoAvatar(size: 60, showHalo: true),
              const SizedBox(width: 14),
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: ThemeProvider.cleoColorOptions.map((opt) {
                    final selected = themeProvider.cleoBodyColor.toARGB32() ==
                        opt.color.toARGB32();
                    return GestureDetector(
                      onTap: () => themeProvider.setCleoBodyColor(opt.color),
                      child: Tooltip(
                        message: opt.name,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: opt.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? CalmFocusColors.midnightNavy
                                  : theme.colorScheme.outline,
                              width: selected ? 3 : 1.5,
                            ),
                          ),
                          child: selected
                              ? Icon(
                                  Icons.check,
                                  size: 18,
                                  color: opt.color.computeLuminance() < 0.35
                                      ? Colors.white
                                      : CalmFocusColors.midnightNavy,
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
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

          // Cleo AI (Pre-Activated + Optional Override)
          Row(
            children: [
              const Text('Cleo AI Assistant',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: CalmFocusColors.sageGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Ready Out-of-the-Box',
                  style: TextStyle(
                    color: CalmFocusColors.sageGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Cleo works automatically with no setup required. Only paste a custom Gemini API key below if you want to use your own.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _apiKeyCtrl,
            obscureText: _obscureKey,
            decoration: InputDecoration(
              labelText: 'Custom Gemini API Key (Optional)',
              suffixIcon: IconButton(
                icon: Icon(
                    _obscureKey ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscureKey = !_obscureKey),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () async {
              await StorageService.saveGeminiApiKey(_apiKeyCtrl.text.trim());
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cleo AI key preference saved!')),
              );
            },
            child: const Text('Save Custom Key'),
          ),
        ],
      ),
    );
  }
}
