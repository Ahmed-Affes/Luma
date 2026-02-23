import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';

import '../service/insights_service.dart';

class Insights extends StatefulWidget {
  const Insights({super.key});

  @override
  State<Insights> createState() => _InsightsState();
}

class _InsightsState extends State<Insights> {
  bool isLoading = true;

  int totalCount = 0;
  int streakk = 0;
  String mood = "—";
  int thisWeekCount = 0;
  String mostActiveDay = "—";
  List<String> recentDreams = [];
  Map<String, double> moods = {
    'Peaceful': 0,
    'Mystical': 0,
    'Intense': 0,
    'Romantic': 0,
    'Nightmare': 0,
    'Surreal': 0,
    'Emotional': 0,
    'Adventurous': 0,
    'Spiritual': 0,
    'Funny': 0,
  };

  final List<String> allMoods = [
    'Peaceful',
    'Mystical',
    'Intense',
    'Romantic',
    'Nightmare',
    'Surreal',
    'Emotional',
    'Adventurous',
    'Spiritual',
    'Funny',
  ];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => isLoading = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => isLoading = false);
      return;
    }

    final uid = user.uid;

    try {
      final total = await InsightsService.getTotalDreams(uid);
      final streak = await InsightsService.getCurrentStreak(uid);
      final top = await InsightsService.getTopMood(uid);
      final week = await InsightsService.getDreamsThisWeek(uid);
      final day = await InsightsService.getMostActiveDay(uid);

      final peaceful = await InsightsService.getMoodCount(uid, "Peaceful");
      final mystical = await InsightsService.getMoodCount(uid, "Mystical");
      final intense = await InsightsService.getMoodCount(uid, "Intense");
      final romantic = await InsightsService.getMoodCount(uid, "Romantic");
      final nightmare = await InsightsService.getMoodCount(uid, "Nightmare");
      final surreal = await InsightsService.getMoodCount(uid, "Surreal");
      final emotional = await InsightsService.getMoodCount(uid, "Emotional");
      final adventurous = await InsightsService.getMoodCount(uid, "Adventurous");
      final spiritual = await InsightsService.getMoodCount(uid, "Spiritual");
      final funny = await InsightsService.getMoodCount(uid, "Funny");

      final list = await InsightsService.recentDreams(uid);

      if (!mounted) return;

      setState(() {
        totalCount = total;
        streakk = streak;
        mood = top;
        thisWeekCount = week;
        mostActiveDay = day;
        moods['Peaceful'] = peaceful.toDouble();
        moods['Mystical'] = mystical.toDouble();
        moods['Intense'] = intense.toDouble();
        moods['Romantic'] = romantic.toDouble();
        moods['Nightmare'] = nightmare.toDouble();
        moods['Surreal'] = surreal.toDouble();
        moods['Emotional'] = emotional.toDouble();
        moods['Adventurous'] = adventurous.toDouble();
        moods['Spiritual'] = spiritual.toDouble();
        moods['Funny'] = funny.toDouble();
        recentDreams = List<String>.from(list);
        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  List<PieChartSectionData> showingSections() {
    return moods.entries
        .where((entry) => entry.value > 0)
        .map((entry) {
      final fontSize = 14.0;
      final color = moooColor(entry.key);
      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${entry.value.toInt()}',
        radius: 65.0,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: const Color(0xffffffff),
          shadows: const [Shadow(color: Colors.black45, blurRadius: 3)],
        ),
      );
    }).toList();
  }

  Color moooColor(String mood) {
    switch (mood.toLowerCase()) {
      case 'peaceful':
        return Colors.green.shade400;
      case 'mystical':
        return Colors.purple.shade400;
      case 'intense':
        return Colors.orange.shade700;
      case 'romantic':
        return Colors.red.shade400;
      case 'nightmare':
        return Colors.red.shade700;
      case 'surreal':
        return Colors.cyan.shade400;
      case 'emotional':
        return Colors.pink.shade400;
      case 'adventurous':
        return Colors.blue.shade600;
      case 'spiritual':
        return Colors.indigo.shade400;
      case 'funny':
        return Colors.amber.shade400;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0B132B),
                    Color(0xFF6C63FF),
                ],
              ),
            ),
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      "Insights 🌙",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE6EAF0),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "🔥 $streakk",
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE6EAF0),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Streak",
                                style: TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "📚 $totalCount",
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE6EAF0),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                "Total Dreams",
                                style: TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 340),
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      decoration: BoxDecoration(
                       color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "🎭 $mood",
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE6EAF0),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Top Mood",
                            style: TextStyle(color: Colors.white60, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Your Mood Breakdown 🎭",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE6EAF0),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 220,
                          child: showingSections().isEmpty
                              ? const Center(
                                  child: Text(
                                    "No dreams yet",
                                    style: TextStyle(color: Colors.white70, fontSize: 16),
                                  ),
                                )
                              : PieChart(
                                  PieChartData(
                                    pieTouchData: PieTouchData(
                                      touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                                    ),
                                    borderData: FlBorderData(show: false),
                                    sectionsSpace: 2,
                                    centerSpaceRadius: 45,
                                    sections: showingSections(),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          allMoods.where((m) => (moods[m] ?? 0) > 0).map((m) => '$m (${(moods[m] ?? 0).toInt()})').join(' • '),
                          style: const TextStyle(color: Colors.white70, fontSize: 15),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "This Week",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE6EAF0),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Dreams this week: $thisWeekCount\nMost active day: $mostActiveDay",
                          style: const TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Recent Dreams 📅",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE6EAF0),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          recentDreams.length >= 2 ? recentDreams[0] + " - " + recentDreams[1] : "",
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          recentDreams.length >= 4 ? recentDreams[2] + " - " + recentDreams[3] : "",
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          recentDreams.length >= 6 ? recentDreams[4] + " - " + recentDreams[5] : "",
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                      strokeWidth: 5,
                    ),
                    SizedBox(height: 24),
                    Text(
                      "Loading insights...",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}