import 'dart:async';
import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'academics_screen.dart';
import 'alarm_ring_screen.dart';
import 'dashboard_screen.dart';
import 'lifestyle_screen.dart';
import 'peachy_chat_screen.dart';
import 'practice_screen.dart';
import 'todo_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  StreamSubscription<AlarmSettings>? _ringSubscription;
  int? _currentlyRingingId;

  @override
  void initState() {
    super.initState();
    _ringSubscription = Alarm.ringStream.stream.listen((alarmSettings) {
      if (_currentlyRingingId == alarmSettings.id) return;
      _currentlyRingingId = alarmSettings.id;

      if (!mounted) return;
      Navigator.of(context)
          .push(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => AlarmRingScreen(alarmSettings: alarmSettings),
            ),
          )
          .then((_) => _currentlyRingingId = null);
    });
  }

  @override
  void dispose() {
    _ringSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(onNavigateTab: (i) => setState(() => _selectedIndex = i)),
      const _StudyHubScreen(),
      const TodoScreen(),
      const LifestyleScreen(),
      const PeachyChatScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Study',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle),
            label: 'To-Do',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Life',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Peachy',
          ),
        ],
      ),
    );
  }
}

class _StudyHubScreen extends StatelessWidget {
  const _StudyHubScreen();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Study & Practice'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Quizzes & Assignments'),
              Tab(text: 'Practice'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AcademicsScreen(),
            PracticeScreen(),
          ],
        ),
      ),
    );
  }
}
