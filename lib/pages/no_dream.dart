import 'package:flutter/material.dart';

import 'dream_gallery.dart';
import 'insights.dart';

class NoDreamScreen extends StatefulWidget {
  const NoDreamScreen({super.key});

  @override
  State<NoDreamScreen> createState() => _NoDreamScreenState();
}

class _NoDreamScreenState extends State<NoDreamScreen> {
  int i = 0;
  final List<Widget> pages = [
    const DreamGallery(),
    const Insights(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "🌙 Luma",
          style: TextStyle(
            color: Color(0xFFE6EAF0),
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0B132B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: pages[i],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: i,
        onTap: (index) {
          setState(() {
            i = index;
          });
        },
        selectedItemColor: const Color(0xFF9D8CFF),
        unselectedItemColor: Colors.grey[400],
        backgroundColor: const Color(0xFF0F1A3F),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_awesome),
            label: 'Dreams',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}