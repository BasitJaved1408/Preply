import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/planner_provider.dart';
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
          // Greeting Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF7A00), Color(0xFFFF9E44)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()}! 👋',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        todayStr,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.92),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => onNavigateTab(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Ask Peachy to plan today →',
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
                GestureDetector(
                  onTap: () => onNavigateTab(4),
                  child: const PeachyAvatar(size: 72),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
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
            accentColor: const Color(0xFFFF7A00),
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
                  accentColor: Colors.deepOrange,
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
                  accentColor: Colors.amber.shade800,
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
            accentColor: Colors.orange.shade800,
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
