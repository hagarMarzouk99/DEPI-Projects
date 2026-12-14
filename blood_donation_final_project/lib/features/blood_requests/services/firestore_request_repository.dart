import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/blood_request_model.dart';
import 'request_repository.dart';

class FirestoreRequestRepository implements RequestRepository {
  FirestoreRequestRepository._();
  static final FirestoreRequestRepository instance =
      FirestoreRequestRepository._();

  final _col = FirebaseFirestore.instance.collection('requests');

  @override
  String get currentUserId => FirebaseAuth.instance.currentUser!.uid;

  @override
  Stream<List<BloodRequestModel>> watchMyRequests() {
    return _col
        .where('userId', isEqualTo: currentUserId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(BloodRequestModel.fromDoc).toList();
      list.sort((a, b) {
        final bt = b.createdAt ?? DateTime.now();
        final at = a.createdAt ?? DateTime.now();
        return bt.compareTo(at);
      });
      return list;
    });
  }

  @override
  Stream<BloodRequestModel?> watchRequest(String id) {
    return _col
        .doc(id)
        .snapshots()
        .map((doc) => doc.exists ? BloodRequestModel.fromDoc(doc) : null);
  }

  @override
  Future<String> createRequest(BloodRequestModel request) async {
    final ref = await _col.add({
      ...request.toMap(),
      'userId': currentUserId,
      'status': 'Active',
      'responsesCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  @override
  Future<void> updateRequest(String id, BloodRequestModel request) {
    return _col.doc(id).update(request.toMap());
  }

  @override
  Future<void> updateStatus(String id, String status) {
    return _col.doc(id).update({'status': status});
  }

  @override
  Future<void> deleteRequest(String id) {
    return _col.doc(id).delete();
  }
}
