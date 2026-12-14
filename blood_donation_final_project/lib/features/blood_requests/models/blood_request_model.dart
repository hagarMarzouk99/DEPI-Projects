import 'package:cloud_firestore/cloud_firestore.dart';

class BloodRequestModel {
  final String id;
  final String userId;
  final String patientName;
  final String hospital;
  final String bloodType;
  final int units;
  final String urgency;
  final DateTime neededAt;
  final String phone;
  final String notes;
  final String status;
  final int responsesCount;
  final DateTime? createdAt;

  const BloodRequestModel({
    this.id = '',
    this.userId = '',
    required this.patientName,
    required this.hospital,
    required this.bloodType,
    required this.units,
    required this.urgency,
    required this.neededAt,
    required this.phone,
    this.notes = '',
    this.status = 'Active',
    this.responsesCount = 0,
    this.createdAt,
  });

  factory BloodRequestModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    return BloodRequestModel(
      id: doc.id,
      userId: d['userId'] ?? '',
      patientName: d['patientName'] ?? '',
      hospital: d['hospital'] ?? '',
      bloodType: d['bloodType'] ?? '',
      units: (d['units'] ?? 1) as int,
      urgency: d['urgency'] ?? 'Routine',
      neededAt: (d['neededAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      phone: d['phone'] ?? '',
      notes: d['notes'] ?? '',
      status: d['status'] ?? 'Active',
      responsesCount: (d['responsesCount'] ?? 0) as int,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientName': patientName,
      'hospital': hospital,
      'bloodType': bloodType,
      'units': units,
      'urgency': urgency,
      'neededAt': Timestamp.fromDate(neededAt),
      'phone': phone,
      'notes': notes,
    };
  }
}
