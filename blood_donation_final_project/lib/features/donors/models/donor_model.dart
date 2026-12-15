class DonorModel {
  final String id;
  final String userId;
  final String name;
  final String bloodType;
  final String phone;
  final String city;
  final bool sharesLocation;
  final String governorate;
  final bool emergencyAlerts, driveReminders;
  final double latitude;
  final double longitude;
  final bool isAvailable;
  final DateTime? lastDonationDate;
  final DateTime createdAt;

  DonorModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.bloodType,
    required this.phone,
    required this.city,
    this.sharesLocation = false,
    this.governorate = '',
    this.emergencyAlerts = false,
    this.driveReminders = false,
    required this.latitude,
    required this.longitude,
    this.isAvailable = true,
    this.lastDonationDate,
    required this.createdAt,
  });

  factory DonorModel.fromMap(Map<String, dynamic> map, String id) {
    return DonorModel(
      id: id,
      sharesLocation:
          map['locationPermission'] == true &&
          map['latitude'] is num &&
          map['longitude'] is num &&
          (map['latitude'] as num).abs() <= 90 &&
          (map['longitude'] as num).abs() <= 180,
      governorate: map['governorate'] ?? '',
      emergencyAlerts: map['emergencyAlerts'] == true,
      driveReminders: map['driveReminders'] == true,
      userId: id,
      name: map['name'] ?? '',
      bloodType: map['bloodType'] ?? '',
      phone: map['phone'] ?? '',
      city: map['city'] ?? '',
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      isAvailable: map['isAvailable'] ?? true,
      lastDonationDate: _toDate(map['lastDonationDate']),
      createdAt: _toDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'bloodType': bloodType,
      'phone': phone,
      'city': city,
      'locationPermission': sharesLocation,
      'governorate': governorate,
      'emergencyAlerts': emergencyAlerts,
      'driveReminders': driveReminders,
      if (sharesLocation) 'latitude': latitude,
      if (sharesLocation) 'longitude': longitude,
      'isAvailable': isAvailable,
      'lastDonationDate': lastDonationDate,
      'createdAt': createdAt,
    };
  }

  static DateTime? _toDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;

    try {
      return value.toDate();
    } catch (_) {
      return null;
    }
  }
}
