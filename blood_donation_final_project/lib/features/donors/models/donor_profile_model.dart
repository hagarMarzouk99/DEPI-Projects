import 'package:drop1/features/donors/models/donor_model.dart';

class DonorProfileModel {
  final String fullName;
  final String phone;
  final String bloodType;
  final String governorate;
  final String city;
  final bool locationPermission;
  final bool availableToDonate;
  final bool emergencyAlerts;
  final bool driveReminders;

  const DonorProfileModel({
    required this.fullName,
    required this.phone,
    required this.bloodType,
    required this.governorate,
    required this.city,
    this.locationPermission = true,
    this.availableToDonate = true,
    this.emergencyAlerts = true,
    this.driveReminders = true,
  });

  Map<String, dynamic> toMap() => {
    'fullName': fullName,
    'phone': phone,
    'bloodType': bloodType,
    'governorate': governorate,
    'city': city,
    'locationPermission': locationPermission,
    'availableToDonate': availableToDonate,
    'emergencyAlerts': emergencyAlerts,
    'driveReminders': driveReminders,
  };

  DonorModel toDonor({
    required String id,
    required String userId,
    required double latitude,
    required double longitude,
  }) {
    return DonorModel(
      id: id,
      sharesLocation: locationPermission,
      governorate: governorate,
      emergencyAlerts: emergencyAlerts,
      driveReminders: driveReminders,
      userId: userId,
      name: fullName,
      bloodType: bloodType,
      phone: phone,
      city: city,
      latitude: latitude,
      longitude: longitude,
      isAvailable: availableToDonate,
      createdAt: DateTime.now(),
    );
  }
}
