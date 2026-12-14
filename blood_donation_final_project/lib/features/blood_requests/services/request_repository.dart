import '../models/blood_request_model.dart';

abstract class RequestRepository {
  String get currentUserId;

  Stream<List<BloodRequestModel>> watchMyRequests();
  Stream<BloodRequestModel?> watchRequest(String id);
  Future<String> createRequest(BloodRequestModel request);
  Future<void> updateRequest(String id, BloodRequestModel request);
  Future<void> updateStatus(String id, String status);
  Future<void> deleteRequest(String id);
}
