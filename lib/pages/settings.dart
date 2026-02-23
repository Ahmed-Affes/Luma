import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:luma/service/export_service.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool notification = true;
  bool morning = true;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();

    if (context.mounted) {
      Navigator.pushNamed(context, "/");
    }
  }

  Future<void> load() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => loading = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('preferences')
          .get();
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          notification = data['notificationEnabled'] ?? true;
          morning = data['morningReminder'] ?? true;
        });
        morningUpdate(morning);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't load settings 😕"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> morningUpdate(bool enableMorning) async {
    try {
      if (enableMorning) {
        await OneSignal.Notifications.requestPermission(true);
        await OneSignal.User.addTags({"morning_reminder": "true"});
      } else {
        await OneSignal.Notifications.clearAll();
        await OneSignal.User.addTags({"morning_reminder": "false"});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Problem with notifications setup"),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> save() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login first'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('preferences')
          .set({
        'notificationEnabled': notification,
        'morningReminder': morning,
        'timestamp': FieldValue.serverTimestamp(),
      });
      morningUpdate(morning);
      success();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't save changes 😔"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> deleteAllUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("You're not logged in"),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

      final dreamsSnapshot = await userRef.collection('dreams').get();
      final batch = FirebaseFirestore.instance.batch();

      for (final doc in dreamsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      batch.delete(userRef.collection('settings').doc('preferences'));

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("All your data has been permanently deleted 🗑️"),
            backgroundColor: Colors.deepOrange,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error deleting data: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void deleteAccount() async {
    try {
      await FirebaseAuth.instance.currentUser?.delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Account deleted successfully"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushNamed(context, "/");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Couldn't delete account 😔"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void success() {
    if (!mounted) return;
    String message;
    Color color;
    if (morning != true) {
      message = 'Morning reminders OFF';
      color = Colors.orange;
    } else if (notification != true) {
      message = 'AI notifications OFF';
      color = Colors.orange;
    } else {
      message = morning ? 'Morning reminders ON' : 'AI notifications ON';
      color = Colors.green;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0B132B),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6C63FF),
          ),
        ),
      );
    }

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
        foregroundColor: const Color(0xFFE6E6FF),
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
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "🔔 Notifications",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Choose which notifications you want",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SwitchListTile(
                    title: const Text(
                      "Generation Notifications",
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: const Text(
                      "Disable or Enable AI Notifications",
                      style: TextStyle(color: Colors.white70),
                    ),
                    value: notification,
                    activeColor: Colors.purple[300],
                    onChanged: (value) {
                      setState(() => notification = value);
                      save();
                    },
                  ),
                  const Divider(color: Colors.white24),
                  SwitchListTile(
                    title: const Text(
                      "Morning Dream Reminder",
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: const Text(
                      "Daily soft morning reminder",
                      style: TextStyle(color: Colors.white70),
                    ),
                    value: morning,
                    activeColor: Colors.purple[300],
                    onChanged: (value) {
                      setState(() => morning = value);
                      save();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "🔒 Privacy & Security",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Keep your dreams safe and private",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    title: const Text(
                      "Export data",
                      style: TextStyle(color: Colors.white),
                    ),
                    subtitle: const Text(
                      "All dreams as professional PDF",
                      style: TextStyle(color: Colors.white70),
                    ),
                    trailing: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white70),
                    onTap: () async {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Creating your PDF journal...")),
                      );
                      await ExportService.exportDreamsAsPdf();
                    },
                  ),
                  const Divider(color: Colors.white24),
                  ListTile(
                    title: const Text(
                      "Delete all data",
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    subtitle: const Text(
                      "This removes everything permanently",
                      style: TextStyle(color: Colors.white70),
                    ),
                    trailing: const Icon(Icons.delete_forever, color: Colors.redAccent),
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: const Color(0xFF1A2340),
                          title: const Text(
                            "Delete ALL data?",
                            style: TextStyle(color: Colors.redAccent),
                          ),
                          content: const Text(
                            "This action cannot be undone.\nAll your dreams and settings will be permanently deleted.",
                            style: TextStyle(color: Colors.white70),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text(
                                "Delete Everything",
                                style: TextStyle(color: Colors.redAccent),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await deleteAllUserData();
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "👤 Account",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Manage your account",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    title: const Text("Logout", style: TextStyle(color: Colors.white)),
                    trailing: const Icon(Icons.logout, color: Colors.orangeAccent),
                    onTap: () => logout(context),
                  ),
                  const Divider(color: Colors.white24),
                  ListTile(
                    title: const Text(
                      "Delete account",
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    trailing: const Icon(Icons.delete, color: Colors.redAccent),
                    onTap: deleteAccount,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Help Support",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Questions, feedback, or just saying hi? We're here.",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    title: const Text("Contact us", style: TextStyle(color: Colors.white)),
                    subtitle: const Text(
                      "c0der.devl0pper@gmail.com",
                      style: TextStyle(color: Colors.white70),
                    ),
                    trailing: const Icon(Icons.mail_outline, color: Colors.white),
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
}