import 'package:flutter/material.dart';

class PrivacyAndData extends StatelessWidget {
  const PrivacyAndData({super.key});

  Widget _buildSection(String title, String? description, List<String> items) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 16),
            Text(
              description,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
          ] else
            const SizedBox(height: 8),
          ...items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "✦",
                      style: TextStyle(
                        color: Color(0xFF6C63FF),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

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

            // Small tag like About page
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  "🔐 Your Dreams Stay Private",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 50),

            // Big centered title like About
            const Center(
              child: Text(
                "Privacy & Data",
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
                "Your dreams are deeply personal. Luma exists to be a safe, judgment-free space. Your data belongs to you — always.",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 17,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 50),

            _buildSection(
              "📥 What We Store",
              "We only keep what you create in the app:",
              [
                "Dream text & voice transcriptions",
                "Saved voice recordings (if you choose)",
                "Emotions, tags & dates you add",
                "AI-generated interpretations",
                "AI-generated dream artwork",
                "Streak & basic journal metadata",
              ],
            ),

            const SizedBox(height: 24),

            _buildSection(
              "🎙 Microphone Usage",
              null,
              [
                "Only used when you tap record",
                "No background or always-on listening",
                "You can review & edit before saving",
              ],
            ),

            const SizedBox(height: 24),

            _buildSection(
              "🤖 How AI Is Used",
              null,
              [
                "To generate your personal interpretation",
                "To create dream artwork from your entry",
                "Your dreams are never used to train models",
                "Processed only when you request it",
              ],
            ),

            const SizedBox(height: 24),

            _buildSection(
              "🔒 Security",
              null,
              [
                "Data encrypted in transit & at rest",
                "Secure connections only",
                "We never sell or share your dreams",
                "No ads or third parties read your content",
              ],
            ),

            const SizedBox(height: 24),

            _buildSection(
              "📤 Your Control",
              null,
              [
                "Export all dreams (PDF + images)",
                "Delete any single dream",
                "Delete your entire journal",
                "Permanently delete account & all data",
              ],
            ),

            const SizedBox(height: 40),

            _buildSection(
              "🧠 Important Note",
              "Luma is not medical or psychological advice.",
              [
                "Interpretations are gentle reflections only",
                "Not diagnoses or therapy",
                "For mental health support, please reach out to a professional",
              ],
            ),
            const SizedBox(height: 50),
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
                    "Your dreams matter. Your privacy matters 🌙",
                    style: TextStyle(color: Colors.white60, fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}