import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ================= SIGN IN =================
  Future<User?> signIn(String email, String password) async {
    final res = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return res.user;
  }

  // ================= GET USER ROLE (users collection) =================
  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _db.collection("users").doc(uid).get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data();
      if (data == null || !data.containsKey("role")) {
        return null;
      }

      // normalize role
      return data['role'].toString().trim().toLowerCase();
    } catch (e) {
      return null;
    }
  }

  // ================= GET FULL USER DOC (leader / coordinator / admin) =================
  Future<Map<String, dynamic>?> getUserDoc(String uid) async {
    final doc = await _db.collection("users").doc(uid).get();
    if (!doc.exists) return null;
    return doc.data();
  }

  // ================= CHECK STUDENT (students collection) =================
  Future<bool> isStudent(String email) async {
    final snap = await _db
        .collection("students")
        .where("email", isEqualTo: email)
        .get();

    return snap.docs.isNotEmpty;
  }

  // ================= CREATE USER IF NOT EXISTS =================
  Future<void> createUserIfNotExists({
    required User user,
    required String name,
    required String role,
    required String department,
  }) async {
    final ref = _db.collection("users").doc(user.uid);
    final doc = await ref.get();

    if (!doc.exists) {
      await ref.set({
        "name": name,
        "email": user.email,
        "role": role.trim().toLowerCase(),
        "department": department,
      });
    }
  }

  // ================= SIGN OUT =================
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
