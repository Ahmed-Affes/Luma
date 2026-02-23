import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();

    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF0F172A),
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFF131A3A),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  "Luma",
                  style: TextStyle(
                    color: Color(0xFFE6EAF0),
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.nights_stay,
                  color: Color(0xFFA78BFA),
                ),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home, color: Color(0xFFE6EAF0)),
            title: const Text(
              "Home",
              style: TextStyle(color: Color(0xFFE6EAF0)),
            ),
            onTap: () {
              Navigator.pop(context); 
              if (ModalRoute.of(context)?.settings.name != '/home') {
                Navigator.pushNamed(context, '/home');
              }
            },
          ),

          ListTile(
            leading: const Icon(Icons.mic, color: Color(0xFF6C63FF)),
            title: const Text(
              "Record Dream",
              style: TextStyle(color: Color(0xFF6C63FF)),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/DreamRecord");
            },
          ),

          ListTile(
            leading: const Icon(Icons.edit, color: Color(0xFF4FD1C5)),
            title: const Text(
              "Write Dream",
              style: TextStyle(color: Color(0xFF4FD1C5)),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/DreamWrite");
            },
          ),

          ListTile(
            leading: const Icon(Icons.insights, color: Color(0xFFF87171)),
            title: const Text(
              "No_Dream",
              style: TextStyle(color: Color(0xFFF87171)),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/NoDream");
            },
          ),

          ListTile(
            leading: const Icon(Icons.group, color: Color(0xFFA78BFA)),
            title: const Text(
              "Community",
              style: TextStyle(color: Color(0xFFA78BFA)),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/Community");
            },
          ),

          const Divider(color: Color(0xFF1E293B), thickness: 1),

          ListTile(
            leading: const Icon(Icons.settings, color: Color(0xFF9CA3AF)),
            title: const Text(
              "Settings",
              style: TextStyle(color: Color(0xFF9CA3AF)),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/Settings");
            },
          ),

          ListTile(
            leading: const Icon(Icons.lock, color: Color(0xFF9CA3AF)),
            title: const Text(
              "Privacy & Data",
              style: TextStyle(color: Color(0xFF9CA3AF)),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/Privacy&Data");
            },
          ),

          ListTile(
            leading: const Icon(Icons.info, color: Color(0xFF9CA3AF)),
            title: const Text(
              "About",
              style: TextStyle(color: Color(0xFF9CA3AF)),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/About");
            },
          ),

          const Spacer(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.red),
            ),
            onTap: () => logout(context),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}