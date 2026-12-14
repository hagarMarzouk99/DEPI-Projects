import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final CollectionReference _users =
      FirebaseFirestore.instance.collection('users');

 
  Future<void> saveUser({
    required String uid,
    required String name,
    required String email,
    required String phone,
    String bloodType = '',
    String area = '',
    String photoUrl = '',
    bool isAvailable = true,
  }) async {
    await _users.doc(uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'bloodType': bloodType,
      'area': area,
      'photoUrl': photoUrl,
      'isAvailable': isAvailable,
    });
  }
 
  Future<Map<String, dynamic>?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    return doc.data() as Map<String, dynamic>?;
  }

  
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _users.doc(uid).update(data);
  }
}
