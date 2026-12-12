import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/alarm_service.dart';
import '../services/storage_service.dart';

class AlarmRingScreen extends StatefulWidget {
  final AlarmSettings alarmSettings;

  const AlarmRingScreen({super.key, required this.alarmSettings});

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<Color?> _bgAnimation;
  late Animation<Color?> _fgAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..repeat(reverse: true);

    _bgAnimation = ColorTween(
      begin: const Color(0xFFD90429), // Urgent Crimson Red
      end: Colors.white,
    ).animate(_pulseController);

    _fgAnimation = ColorTween(
      begin: Colors.white,
      end: const Color(0xFFD90429),
    ).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _onDismiss() async {
    await AlarmService.dismissAlarm(widget.alarmSettings.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _onSnooze() async {
    await AlarmService.snoozeAlarm(widget.alarmSettings);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final snoozeMins = StorageService.snoozeMinutes;
    final timeFormatted = DateFormat('hh:mm a').format(DateTime.now());

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, _) {
        final bg = _bgAnimation.value ?? const Color(0xFFD90429);
        final fg = _fgAnimation.value ?? Colors.white;

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Icon(Icons.alarm_on, size: 72, color: fg),
                      const SizedBox(height: 12),
                      Text(
                        timeFormatted,
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        widget.alarmSettings.notificationSettings.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.alarmSettings.notificationSettings.body,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: fg.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 64,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: fg,
                            foregroundColor: bg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: _onDismiss,
                          icon: const Icon(Icons.stop_circle, size: 30),
                          label: const Text(
                            'DISMISS',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 58,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: fg,
                            side: BorderSide(color: fg, width: 2.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: _onSnooze,
                          icon: const Icon(Icons.snooze, size: 26),
                          label: Text(
                            'Snooze $snoozeMins min',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
