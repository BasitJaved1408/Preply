import 'package:flutter/material.dart';
import 'gym_screen.dart';
import 'hobbies_screen.dart';
import 'watchlist_screen.dart';

class LifestyleScreen extends StatelessWidget {
  const LifestyleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lifestyle & Routine'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Gym'),
              Tab(text: 'Hobbies'),
              Tab(text: 'To Watch'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            GymScreen(embedded: true),
            HobbiesScreen(),
            WatchlistScreen(),
          ],
        ),
      ),
    );
  }
}
