import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Fetch all students
  Future<List<Map<String, dynamic>>> getStudents() async {
    final snap = await _db.collection("students").get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // Add event report
  Future<void> addEventReport(Map<String, dynamic> data) async {
    await _db.collection("event_reports").add(data);
  }
}
