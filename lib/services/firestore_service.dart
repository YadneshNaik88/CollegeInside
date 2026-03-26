import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Save user profile to Firestore
  Future<String?> saveProfile({
    required String name,
    required String year,
    required String course,
    required String hometown,
    required String type,
    required List<String> interests,
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return 'User not logged in.';

      await _db.collection('users').doc(uid).set({
        'name': name,
        'year': year,
        'course': course,
        'hometown': hometown,
        'type': type,
        'interests': interests,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return null; // null means success
    } catch (e) {
      return e.toString();
    }
  }

  // Get current user profile
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;

      final doc = await _db.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }
}
