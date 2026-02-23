import 'package:cloud_firestore/cloud_firestore.dart';

class InsightsService {
  static Future<int> getTotalDreams(String uid) async {
    try {
      final db = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('dreams')
          .get();

      return db.size;
    } catch (e) {
      print("Error loading dreams: $e");
      return 0;
    }
  }

  static Future<int> getCurrentStreak(String uid) async {
    try {
      final db = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('dreams')
          .get();

      if (db.size == 0) {
        return 0;
      }

      int streak = 0;
      DateTime dayToCheck = DateTime.now();

      while (true) {
        final checkDay = DateTime(dayToCheck.year, dayToCheck.month, dayToCheck.day);
        bool found = false;

        for (var doc in db.docs) {
          Timestamp? ts = doc['timestamp'];
          if (ts == null) break;

          DateTime dreamTime = ts.toDate();
          DateTime dreamDay = DateTime(dreamTime.year, dreamTime.month, dreamTime.day);
           
          if (dreamDay.isAtSameMomentAs(checkDay)) {
            found = true;
            break;
          }
        }

        if (!found) break;

        streak++;
        dayToCheck = dayToCheck.subtract(const Duration(days: 1));
      }

      return streak;
    } catch (e) {
      return 0;
    }
  }

  static Future<String> getTopMood(String uid) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('dreams')
          .get();

      List<String> allMoods = [];
      for (var dream in snapshot.docs) {
        String? dreamMood = dream['mood'] as String?;
        if (dreamMood != null) {
          allMoods.add(dreamMood);
        }
      }

      if (allMoods.isEmpty) {
        return "No moods";
      }

      String mostCommon = allMoods[0];
      int highestCount = 0;

      for (int i = 0; i < allMoods.length; i++) {
        String currentMood = allMoods[i];
        int count = 0;
        for (int j = 0; j < allMoods.length; j++) {
          if (allMoods[j] == currentMood) {
            count++;
          }
        }
        if (count > highestCount) {
          highestCount = count;
          mostCommon = currentMood;
        }
      }

      return mostCommon;
    } catch (e) {
      return "—";
    }
  }
  static Future<int> getDreamsThisWeek(String uid) async {
    try {
      final db = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('dreams')
          .get();

      final now = DateTime.now();
      final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
      final sunday = now.add(Duration(days: 7 - now.weekday));

      int count = 0;

      for (var doc in db.docs) {
        Timestamp? ts = doc['timestamp'];
        if (ts == null) continue;
        
        final dreamDate = ts.toDate();
        
        if (dreamDate.isAfter(monday) && 
            (dreamDate.isBefore(sunday) || dreamDate.isAtSameMomentAs(sunday))) {
          count++;
        }
      }

      return count;
      
    } catch (e) {
      return 0;
    }
  }

  static Future<String> getMostActiveDay(String uid) async {
    try {
      final dreams = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('dreams')
          .get();

      final count = [0, 0, 0, 0, 0, 0, 0];
      
      for (final dream in dreams.docs) {
        final timestamp = dream['timestamp'];
        if (timestamp == null) continue;
        
        final date = timestamp.toDate();
        final weekday = date.weekday;
        count[weekday - 1]++;
      }

      int max = 0;
      for (int i = 1; i < 7; i++) {
        if (count[i] > count[max]) {
          max = i;
        }
      }

      final days = [
        "Monday", "Tuesday", "Wednesday",
        "Thursday", "Friday", "Saturday", "Sunday"
      ];
      if (count[max] >0){
        return days[max];
      }
      else{
        return "_";
      }
      
    } catch (e) {
      return "—";
    }
  }
  static Future <int> getMoodCount(String uid,String m) async{
    try{
      int count = 0;
      final dreams = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('dreams')
            .get();
      for (final dream in dreams.docs) {
        final mood = dream['mood'];
        if (mood == m){
          count++;
        }
      }
      return count;
    }
    catch(_){
      return 0;
    }
  }
   static Future <List> recentDreams(String uid) async{
      List l = [];
      final dreams = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('dreams')
            .get();
      final today = DateTime.now();
      final yesterday = today.subtract(Duration(days: 1));
      final twoDaysAgo = today.subtract(Duration(days: 2));
      for (final dream in dreams.docs) {
        final timestamp = dream["timestamp"] as Timestamp;
        final date = timestamp.toDate();
        if (date.year == today.year && date.month == today.month && date.day == today.day){
          l.add(dream["title"]);
          l.add(dream["mood"]);
        }
        if (date.year == yesterday.year && date.month == yesterday.month && date.day == yesterday.day){
          l.add(dream["title"]);
          l.add(dream["mood"]);
        }
        if (date.year == twoDaysAgo.year && date.month == twoDaysAgo.month && date.day == twoDaysAgo.day){
          l.add(dream["title"]);
          l.add(dream["mood"]);
        }
      }
      return l;
      
    }
  } 
