import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DreamGallery extends StatelessWidget {
  const DreamGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please sign in")),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B132B), Color(0xFF6C63FF)],
          ),
        ),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 30),
              child: Row(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: Color.fromARGB(255, 119, 6, 223)),
                      const SizedBox(width: 5),
                      StreamBuilder(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .collection('dreams')
                            .snapshots(),
                        builder: (context, snapshot) {
                          int count = 0;
                          if (snapshot.hasData) {
                            count = snapshot.data!.docs.length;
                          }
                          return Text(
                            "$count dreams captured",
                            style: const TextStyle(
                              color: Color.fromARGB(170, 255, 255, 255),
                              fontSize: 16,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.date_range,
                          color: Color.fromARGB(255, 119, 6, 223)),
                      const SizedBox(width: 5),
                      Text(
                        DateFormat('MMMM yyyy').format(DateTime.now()),
                        style: TextStyle(
                          color: Color.fromARGB(170, 255, 255, 255),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .collection('dreams')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Something went wrong',
                        style: TextStyle(color: Colors.red));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No dreams yet",
                        style: TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    );
                  }

                  final dreams = snapshot.data!.docs;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.59,
                    ),
                    itemCount: dreams.length,
                    itemBuilder: (context, index) {
                      final doc = dreams[index];
                      final data = doc.data();

                      String title = data['title'] ?? "Untitled Dream";
                      String mood = data['mood'] ?? "";
                      String desc = data['generatedText'] ?? "";
                      String imageUrl = data['imageUrl'] ?? "";

                      String date = "";
                      if (data['timestamp'] != null) {
                        Timestamp ts = data['timestamp'];
                        DateTime d = ts.toDate();
                        date = "${d.day} ${month(d.month)}";
                      }

                      bool isShared = data['isShare'] == true;

                      Color moodColor = colorMood(mood);

                      return GestureDetector(
                        onTap: () {
                          modal(
                            context,
                            doc.id,
                            title,
                            desc,
                            imageUrl,
                            isShared,
                          );
                        },
                        child: dreamCard(
                          mood: mood,
                          title: title,
                          date: date,
                          moodColor: moodColor,
                          hasImage: imageUrl.isNotEmpty,
                          imageUrl: imageUrl,
                          isShared: isShared,
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  String month(int month) {
    const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return months[month - 1];
  }

  Color colorMood(String mood) {
    switch (mood) {
      case "Peaceful":
        return const Color.fromARGB(255, 70, 245, 204);
      case "Mystical":
        return const Color(0xFF7C4DFF);
      case "Intense":
        return Colors.redAccent;
      case "Romantic":
        return Colors.pinkAccent;
      case "Nightmare":
        return const Color(0xFFB71C1C);
      case "Surreal":
        return const Color(0xFF00E5FF);
      case "Emotional":
        return const Color(0xFF5C6BC0);
      case "Adventurous":
        return Colors.orangeAccent;
      case "Spiritual":
        return const Color(0xFFB39DDB);
      case "Funny":
        return const Color.fromARGB(255, 98, 228, 69);
      default:
        return Colors.purpleAccent;
    }
  }

  Widget dreamCard({
    required String mood,
    required String title,
    required String date,
    required Color moodColor,
    required bool hasImage,
    required String imageUrl,
    required bool isShared,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white.withOpacity(0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              height: 180,
              width: double.infinity,
              color: Colors.grey.withOpacity(0.2),
              child: hasImage
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 180,
                    )
                  : const Center(
                      child: Icon(Icons.cloud, color: Colors.white30, size: 60),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: moodColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        mood.isEmpty ? "No mood" : mood,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isShared) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.public,
                        color: Colors.greenAccent,
                        size: 18,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    height: 1.18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void modal(
    BuildContext context,
    String docId,
    String title,
    String description,
    String imageUrl,
    bool isShared,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 50,
                  height: 5,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 26,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isShared ? "Shared in community" : "Private dream",
                        style: TextStyle(
                          color: isShared ? Colors.greenAccent : Colors.white54,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (imageUrl.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            imageUrl,
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      const SizedBox(height: 20),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Delete button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.delete_forever, color: Colors.white),
                          label: const Text(
                            "Delete this dream",
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final bool? shouldDelete = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                backgroundColor: const Color(0xFF1E293B),
                                title: const Text('Delete dream',
                                    style: TextStyle(color: Colors.white)),
                                content: const Text(
                                  'This action cannot be undone.',
                                  style: TextStyle(color: Colors.white70),
                                ),
                                actions: [
                                  TextButton(
                                    child: const Text('Cancel',
                                        style: TextStyle(color: Colors.white70)),
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, false),
                                  ),
                                  TextButton(
                                    child: const Text('Delete',
                                        style: TextStyle(color: Colors.redAccent)),
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, true),
                                  ),
                                ],
                              ),
                            );

                            if (shouldDelete != true) return;
                            if (!context.mounted) return;

                            try {
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(FirebaseAuth.instance.currentUser!.uid)
                                  .collection('dreams')
                                  .doc(docId)
                                  .delete();

                              if (!context.mounted) return;
                              Navigator.pop(context);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Dream deleted")),
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Failed to delete: $e")),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}