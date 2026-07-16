import 'package:flutter/material.dart';

import '../services/app_data_service.dart';
import 'workout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isLoading = true;
  bool workoutCompleted = false;

  int streak = 0;
  int totalWorkouts = 0;

  String name = 'Sourabh';
  double weight = 65;
  double goalWeight = 70;
  String aiWorkoutTitle = "";
  bool hasAIWorkout = false;
  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final savedWorkoutCompleted =
        await AppDataService.isWorkoutCompletedToday();

    final savedStreak = await AppDataService.getStreak();

    final savedTotalWorkouts = await AppDataService.getTotalWorkouts();

    final savedName = await AppDataService.getName();

    final savedWeight = await AppDataService.getWeight();

    final savedGoalWeight = await AppDataService.getGoalWeight();
    final savedAIWorkout =
             await AppDataService.getAIWorkoutTitle() ?? "";

    final hasWorkout = await AppDataService.hasAIWorkout();

    if (!mounted) return;

    setState(() {
      workoutCompleted = savedWorkoutCompleted;
      streak = savedStreak;
      totalWorkouts = savedTotalWorkouts;
      name = savedName;
      weight = savedWeight;
      goalWeight = savedGoalWeight;
      aiWorkoutTitle = savedAIWorkout;
      hasAIWorkout = hasWorkout;
      isLoading = false;
    });
  }

  Future<void> openWorkout() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WorkoutScreen()),
    );

    await loadData();
  }

  String get greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning';
    }

    if (hour < 17) {
      return 'Good Afternoon';
    }

    return 'Good Evening';
  }

  String get todayWorkout {
    switch (DateTime.now().weekday) {
      case 1:
        return 'CHEST + TRICEPS';

      case 2:
        return 'BACK + BICEPS';

      case 3:
        return 'SHOULDER DAY';

      case 4:
        return 'LEG DAY';

      case 5:
        return 'ARMS DAY';

      case 6:
        return 'FULL BODY';

      case 7:
        return 'RECOVERY DAY';

      default:
        return 'WORKOUT';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0C),
        elevation: 0,
        title: const Text(
          'ZenFit',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFC8F135)),
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFC8F135)),
            )
          : RefreshIndicator(
              color: const Color(0xFFC8F135),
              backgroundColor: const Color(0xFF151515),
              onRefresh: loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting 👋',
                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151515),
                        borderRadius: BorderRadius.circular(22),
                        border: workoutCompleted
                            ? Border.all(
                                color: const Color(0xFFC8F135),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workoutCompleted
                                ? 'TODAY COMPLETED ✓'
                                : "TODAY'S PLAN",
                            style: const TextStyle(
                              color: Color(0xFFC8F135),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            hasAIWorkout ? aiWorkoutTitle : todayWorkout,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            hasAIWorkout
                                ? 'Your AI generated workout is ready.'
                                : workoutCompleted
                                ? 'Great work! Your workout is saved.'
                                : 'Complete your workout and keep the streak alive.',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: openWorkout,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFC8F135),
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: Text(
                                hasAIWorkout
                                    ? 'START AI WORKOUT'
                                    : workoutCompleted
                                    ? 'VIEW WORKOUT'
                                    : 'START WORKOUT',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            icon: Icons.local_fire_department_rounded,
                            value: '$streak',
                            title: 'Day Streak',
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _statCard(
                            icon: Icons.fitness_center_rounded,
                            value: '$totalWorkouts',
                            title: 'Workouts',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _statCard(
                            icon: Icons.monitor_weight_rounded,
                            value: '${weight.toStringAsFixed(1)} kg',
                            title: 'Current',
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _statCard(
                            icon: Icons.flag_rounded,
                            value: '${goalWeight.toStringAsFixed(1)} kg',
                            title: 'Goal',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151515),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFF222222),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Color(0xFFC8F135),
                              size: 28,
                            ),
                          ),

                          const SizedBox(width: 14),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ZenFit AI Coach',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Ask about workouts, recovery and muscle gain.',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String title,
  }) {
    return Container(
      height: 125,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFFC8F135), size: 24),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 3),

          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }
}
