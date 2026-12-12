import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/planner_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/peachy_avatar.dart';
import '../widgets/summary_card.dart';
import 'gym_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const DashboardScreen({super.key, required this.onNavigateTab});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final theme = Theme.of(context);
    final todayStr = DateFormat('EEEE, MMMM d').format(DateTime.now());

    final pendingAcademics =
        planner.academics.where((a) => !a.isDone).toList();
    final pendingTodos = planner.todos.where((t) => !t.isCompleted).toList();
    final todayGym = planner.todayGymDay;
    final nextAlarm = planner.nextUpcomingReminder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preply'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Calm Focus Greeting Header Card with Floating Cleo Mascot
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: CalmFocusColors.midnightNavy,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: CalmFocusColors.deepSlateBg.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()}!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        todayStr,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () => onNavigateTab(4),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.24),
                            ),
                          ),
                          child: const Text(
                            'Ask Cleo to plan today →',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => onNavigateTab(4),
                  child: const CleoAvatar(size: 74, showHalo: true),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text(
            'Today\'s Overview',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),

          // Next Reminder Hero Card
          SummaryCard(
            title: 'Next Alarm Reminder',
            value: nextAlarm != null
                ? DateFormat('EEE, hh:mm a').format(nextAlarm.dateTime)
                : 'No upcoming alarms',
            subtitle: nextAlarm != null
                ? '${nextAlarm.category}: ${nextAlarm.title}'
                : 'Tap any section to schedule alarm reminders',
            icon: Icons.alarm_on,
            accentColor: nextAlarm != null
                ? CalmFocusColors.softCoral
                : CalmFocusColors.midnightNavy,
          ),

          const SizedBox(height: 10),

          // 2-Column Summary Grid
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                  title: 'Quizzes & Tasks',
                  value: '${pendingAcademics.length} Due',
                  subtitle: pendingAcademics.isNotEmpty
                      ? '${pendingAcademics.first.subject} (${DateFormat('MMM d').format(pendingAcademics.first.dueDateTime)})'
                      : 'All caught up!',
                  icon: Icons.assignment_late_outlined,
                  accentColor: pendingAcademics.isNotEmpty
                      ? CalmFocusColors.softCoral
                      : CalmFocusColors.sageGreen,
                  onTap: () => onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SummaryCard(
                  title: 'Pending To-Dos',
                  value: '${pendingTodos.length} Left',
                  subtitle: pendingTodos.isNotEmpty
                      ? pendingTodos.first.title
                      : 'Zero tasks pending',
                  icon: Icons.checklist_rounded,
                  accentColor: pendingTodos.isNotEmpty
                      ? CalmFocusColors.midnightNavy
                      : CalmFocusColors.sageGreen,
                  onTap: () => onNavigateTab(2),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Today's Gym Card
          SummaryCard(
            title: 'Today\'s Gym (${todayGym.dayName})',
            value: todayGym.isRestDay
                ? 'Rest & Recovery Day'
                : todayGym.workoutName,
            subtitle: todayGym.isRestDay
                ? 'Stretch, hydrate, and recharge!'
                : 'Session at ${todayGym.gymHour.toString().padLeft(2, '0')}:${todayGym.gymMinute.toString().padLeft(2, '0')} • Alarm rings 2h before',
            icon: Icons.fitness_center,
            accentColor: CalmFocusColors.sageGreen,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GymScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
