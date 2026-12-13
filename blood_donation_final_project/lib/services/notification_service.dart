import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final CollectionReference _col =
      FirebaseFirestore.instance.collection('notifications');
 
  Stream<QuerySnapshot> getNotifications(String uid) {
    return _col.where('userId', isEqualTo: uid).snapshots();
  }

 
  Future<void> markAsRead(String id) async {
    await _col.doc(id).update({'isRead': true});
  }
 
  Future<void> markAllAsRead(String uid) async {
    final snap = await _col
        .where('userId', isEqualTo: uid)
        .where('isRead', isEqualTo: false)
        .get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

 
  Future<void> addNotification({
    required String userId,
    required String type,
    required String title,
    required String body,
  }) async {
    await _col.add({
      'userId': userId,
      'type': type,
      'title': title,
      'body': body,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });
  }
}
