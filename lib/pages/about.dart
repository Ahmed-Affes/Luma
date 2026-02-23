import 'package:flutter/material.dart';

class About extends StatelessWidget {
  const About({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B132B),
        foregroundColor: Colors.white,
        title: const Text(
          "🌙 Luma",
          style: TextStyle(
            color: Color(0xFFE6EAF0),
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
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
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 30),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  "✨ Your Dream Companion",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 50),
            const Center(
              child: Text(
                "Transform Your\nDreams Into Light",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "Luma is your gentle companion for capturing, understanding, and cherishing the mysterious world of your dreams.",
                style: TextStyle(color: Colors.white70, fontSize: 17, height: 1.6),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 60),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "🌙 What is Luma?",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Luma is a dream journaling app designed for those quiet moments when you first wake up. Whether you speak or write, Luma captures your dreams before they fade away, transforming them into beautiful art and gentle interpretations.",
                    style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.6),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "Built with care and empathy, Luma understands that dreams can bring joy, wonder, or sometimes anxiety. That's why we've included calming tools to help you process whatever your subconscious brings to light.",
                    style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 50),
            const Center(
              child: Text(
                "Why Choose Luma?",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 30),
            featureBox("⚡", "Instant Capture", "Record dreams by voice or text the moment you wake up. Our intuitive interface respects your groggy morning state.", const Color(0xFF9C27B0)),
            const SizedBox(height: 20),
            featureBox("🧠", "AI Dream Art", "Watch your dreams transform into stunning, abstract artwork generated uniquely from your experience.", const Color(0xFF00D4AA)),
            const SizedBox(height: 20),
            featureBox("❤️", "Gentle Insights", "Receive kind, reassuring interpretations that highlight symbols and meanings without judgment.", const Color(0xFFE91E63)),
            const SizedBox(height: 20),
            featureBox("🛡️", "Calm Mode", "Built-in breathing exercises and grounding techniques for when dreams bring anxiety.", const Color(0xFFFF9800)),
            const SizedBox(height: 60),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  Text(
                    "Our Mission",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    "We believe every dream matters. Luma exists to help you remember, understand, and appreciate the nightly journeys your mind creates. Because in understanding our dreams, we understand ourselves a little better.",
                    style: TextStyle(color: Colors.white70, fontSize: 17, height: 1.6),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
            const Center(
              child: Column(
                children: [
                  Text(
                    "🌙 Luma",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Your dreams matter 🌙",
                    style: TextStyle(color: Colors.white60, fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  static Widget featureBox(String icon, String title, String text, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(icon, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}