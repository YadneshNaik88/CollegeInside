import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

Future<List<Map<String, dynamic>>> getCommunityMembers(
    String communityId) async {
  try {
    final snapshot = await _db
        .collection('community_members')
        .where('communityId', isEqualTo: communityId)
        .get();

    List<Map<String, dynamic>> members = [];

    for (final doc in snapshot.docs) {
      final uid = doc.data()['uid'] as String;
      final profile = await getUserProfile(uid);
      if (profile != null) {
        members.add({
          ...profile,
          'uid': uid,
        });
      }
    }

    return members;
  } catch (e) {
    print('Error getting members: $e');
    return [];
  }
}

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

  // Count communities joined by user
  Future<int> getCommunitiesCount() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return 0;
      final snapshot = await _db
          .collection('community_members')
          .where('uid', isEqualTo: uid)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // Count unique conversations (connections)
  Future<int> getConnectionsCount() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return 0;
      final snapshot = await _db
          .collection('chats')
          .where('users', arrayContains: uid)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // Count total messages sent (karma)
  Future<int> getKarmaCount() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return 0;

      // Get all chats user is part of
      final chatsSnap = await _db
          .collection('chats')
          .where('users', arrayContains: uid)
          .get();

      int total = 0;
      for (final chat in chatsSnap.docs) {
        final messagesSnap = await chat.reference
            .collection('messages')
            .where('senderId', isEqualTo: uid)
            .get();
        total += messagesSnap.docs.length;
      }
      return total;
    } catch (e) {
      return 0;
    }
  }

  // Join a community
  Future<void> joinCommunity(String communityId, String communityName) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;

      // Add to community_members
      await _db.collection('community_members').doc('${communityId}_$uid').set({
        'uid': uid,
        'communityId': communityId,
        'communityName': communityName,
        'joinedAt': FieldValue.serverTimestamp(),
      });

      // Increment member count
      await _db.collection('communities').doc(communityId).set({
        'name': communityName,
        'memberCount': FieldValue.increment(1),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error joining community: $e');
    }
  }

  // Leave a community
  Future<void> leaveCommunity(String communityId) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;

      // Remove from community_members
      await _db
          .collection('community_members')
          .doc('${communityId}_$uid')
          .delete();

      // Decrement member count
      await _db.collection('communities').doc(communityId).update({
        'memberCount': FieldValue.increment(-1),
      });
    } catch (e) {
      print('Error leaving community: $e');
    }
  }

  // Get communities joined by current user
  Future<List<String>> getJoinedCommunityIds() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return [];

      final snapshot = await _db
          .collection('community_members')
          .where('uid', isEqualTo: uid)
          .get();

      return snapshot.docs
          .map((doc) => doc.data()['communityId'] as String)
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Get real member count for a community
  Stream<int> getCommunityMemberCount(String communityId) {
    return _db
        .collection('community_members')
        .where('communityId', isEqualTo: communityId)
        .snapshots()
        .map((snap) => snap.docs.length);
  }

  // Check if current user is admin
  Future<bool> isAdmin() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return false;
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data()?['role'] == 'admin';
    } catch (e) {
      return false;
    }
  }

  // Add event
  Future<String?> addEvent({
    required String title,
    required String date,
    required String location,
    required String colorHex,
  }) async {
    try {
      await _db.collection('events').add({
        'title': title,
        'date': date,
        'location': location,
        'colorHex': colorHex,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Delete event
  Future<void> deleteEvent(String eventId) async {
    await _db.collection('events').doc(eventId).delete();
  }

  // Get events stream
  Stream<QuerySnapshot> getEvents() {
    return _db
        .collection('events')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Update mess menu
  Future<String?> updateMessMenu({
    required String lunch,
    required double lunchRating,
    required String dinner,
    required double dinnerRating,
  }) async {
    try {
      await _db.collection('mess_menu').doc('today').set({
        'lunch': lunch,
        'lunchRating': lunchRating,
        'dinner': dinner,
        'dinnerRating': dinnerRating,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Get mess menu stream
  Stream<DocumentSnapshot> getMessMenu() {
    return _db.collection('mess_menu').doc('today').snapshots();
  }

  // Add announcement
  Future<String?> addAnnouncement({
    required String title,
    required String body,
  }) async {
    try {
      await _db.collection('announcements').add({
        'title': title,
        'body': body,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Delete announcement
  Future<void> deleteAnnouncement(String id) async {
    await _db.collection('announcements').doc(id).delete();
  }

  // Get announcements stream
  Stream<QuerySnapshot> getAnnouncements() {
    return _db
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Create a community
  Future<void> createCommunity({
    required String id,
    required String name,
    required String description,
    required String type,
    required String iconName,
    required String colorHex,
    String? hometown,
  }) async {
    await _db.collection('communities').doc(id).set({
      'id': id,
      'name': name,
      'description': description,
      'type': type, // 'open' or 'hometown'
      'iconName': iconName,
      'colorHex': colorHex,
      'hometown': hometown ?? '',
      'memberCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Get all communities stream
  Stream<QuerySnapshot> getAllCommunities() {
    return _db
        .collection('communities')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Auto create and join hometown community
  Future<void> autoJoinHometownCommunity(String hometown) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;
      if (hometown.isEmpty || hometown == 'Other') return;

      // Create community ID from hometown
      final communityId =
          'hometown_${hometown.toLowerCase().replaceAll(' ', '_')}';

      // Create community if doesn't exist
      final doc = await _db.collection('communities').doc(communityId).get();

      if (!doc.exists) {
        await createCommunity(
          id: communityId,
          name: '$hometown Students',
          description: 'All MIT AOE students from $hometown',
          type: 'hometown',
          iconName: 'location_city',
          colorHex: '#1B2A6B',
          hometown: hometown,
        );
      }

      // Auto join
      await joinCommunity(communityId, '$hometown Students');
    } catch (e) {
      print('Error auto joining hometown: $e');
    }
  }

  // Get communities by type
  Stream<QuerySnapshot> getCommunitiesByType(String type) {
    return _db
        .collection('communities')
        .where('type', isEqualTo: type)
        .snapshots();
  }
  // Get all faculty stream
Stream<QuerySnapshot> getFaculty() {
  return _db
      .collection('faculty')
      .snapshots();
}

// Add faculty
Future<String?> addFaculty({
  required String name,
  required String department,
  required String cabin,
  required String building,
  required String email,
  required double lat,
  required double lng,
}) async {
  try {
    await _db.collection('faculty').add({
      'name': name,
      'department': department,
      'cabin': cabin,
      'building': building,
      'email': email,
      'lat': lat,
      'lng': lng,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return null;
  } catch (e) {
    return e.toString();
  }
}

// Update faculty
Future<String?> updateFaculty({
  required String docId,
  required String name,
  required String department,
  required String cabin,
  required String building,
  required String email,
  required double lat,
  required double lng,
}) async {
  try {
    await _db.collection('faculty').doc(docId).update({
      'name': name,
      'department': department,
      'cabin': cabin,
      'building': building,
      'email': email,
      'lat': lat,
      'lng': lng,
    });
    return null;
  } catch (e) {
    return e.toString();
  }
}

// Delete faculty
Future<void> deleteFaculty(String docId) async {
  await _db.collection('faculty').doc(docId).delete();
}
}
// Get all members of a community with their profile data
