import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  // Get all users except current user
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final uid = _auth.currentUser?.uid;
      final snapshot = await _db.collection('users').get();

      return snapshot.docs
          .where((doc) => doc.id != uid) // exclude current user
          .map((doc) => {...doc.data(), 'uid': doc.id})
          .toList();
    } catch (e) {
      print('Error getting users: $e');
      return [];
    }
  }

  // Get users by hometown
  Future<List<Map<String, dynamic>>> getUsersByHometown(String hometown) async {
    try {
      final uid = _auth.currentUser?.uid;
      final snapshot = await _db
          .collection('users')
          .where('hometown', isEqualTo: hometown)
          .get();

      return snapshot.docs
          .where((doc) => doc.id != uid)
          .map((doc) => {...doc.data(), 'uid': doc.id})
          .toList();
    } catch (e) {
      print('Error getting users by hometown: $e');
      return [];
    }
  }

  // Get users by interest
  Future<List<Map<String, dynamic>>> getUsersByInterest(String interest) async {
    try {
      final uid = _auth.currentUser?.uid;
      final snapshot = await _db
          .collection('users')
          .where('interests', arrayContains: interest)
          .get();

      return snapshot.docs
          .where((doc) => doc.id != uid)
          .map((doc) => {...doc.data(), 'uid': doc.id})
          .toList();
    } catch (e) {
      print('Error getting users by interest: $e');
      return [];
    }
  }

  // Get users by course
  Future<List<Map<String, dynamic>>> getUsersByCourse(String course) async {
    try {
      final uid = _auth.currentUser?.uid;
      final snapshot = await _db
          .collection('users')
          .where('course', isEqualTo: course)
          .get();

      return snapshot.docs
          .where((doc) => doc.id != uid)
          .map((doc) => {...doc.data(), 'uid': doc.id})
          .toList();
    } catch (e) {
      print('Error getting users by course: $e');
      return [];
    }
  }

  // Generate a consistent chat ID from two user IDs
  String getChatId(String uid1, String uid2) {
    final sorted = [uid1, uid2]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  // Send a message
  Future<void> sendMessage({
    required String otherUid,
    required String text,
  }) async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return;

    final chatId = getChatId(myUid, otherUid);

    // Create or update chat document
    await _db.collection('chats').doc(chatId).set({
      'users': [myUid, otherUid],
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Add message to subcollection
    await _db.collection('chats').doc(chatId).collection('messages').add({
      'text': text,
      'senderId': myUid,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Get messages stream (real time)
  Stream<QuerySnapshot> getMessages(String otherUid) {
    final myUid = _auth.currentUser?.uid ?? '';
    final chatId = getChatId(myUid, otherUid);

    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // Get all chats for current user
  Stream<QuerySnapshot> getMyChats() {
    final myUid = _auth.currentUser?.uid ?? '';
    return _db
        .collection('chats')
        .where('users', arrayContains: myUid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }

  // Get any user's profile by UID
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }
}
