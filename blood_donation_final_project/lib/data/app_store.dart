import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class StateStorage {
  Future<String?> read();
  Future<void> write(String value);
}

class DeviceStorage implements StateStorage {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const _key = 'lifedrop_state_v1';

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<void> write(String value) => _preferences.setString(_key, value);
}

enum RequestStatus { active, completed, cancelled }

const bloodTypes = ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'];
const donorAreas = ['Midtown West', "Hell's Kitchen", 'Chelsea'];

class Donor {
  const Donor(this.id, this.name, this.bloodType, this.area, this.distanceKm,
      this.available, this.latitude, this.longitude);
  final String id, name, bloodType, area;
  final double distanceKm, latitude, longitude;
  final bool available;
}

const sampleDonors = [
  Donor('elena', 'Elena Rosales', 'O-', 'Midtown West', .8, true, 40.758, -73.991),
  Donor('marcus', 'Marcus Chen', 'O+', "Hell's Kitchen", 1.2, true, 40.765, -73.994),
  Donor('priya', 'Priya Patel', 'A+', 'Chelsea', 1.9, false, 40.746, -74.001),
];

List<Donor> filterDonors({String bloodType = 'All', String area = 'All',
    double maxDistanceKm = double.infinity}) => sampleDonors.where((donor) =>
      (bloodType == 'All' || donor.bloodType == bloodType) &&
      (area == 'All' || donor.area == area) &&
      donor.distanceKm <= maxDistanceKm).toList();

class BloodRequest {
  const BloodRequest({required this.id, required this.hospital,
    required this.bloodType, required this.units, this.urgent = false,
    this.status = RequestStatus.active});
  final String id, hospital, bloodType;
  final int units;
  final bool urgent;
  final RequestStatus status;

  BloodRequest withStatus(RequestStatus value) => BloodRequest(id: id,
    hospital: hospital, bloodType: bloodType, units: units, urgent: urgent, status: value);

  Map<String, Object?> toJson() => {'id': id, 'hospital': hospital,
    'bloodType': bloodType, 'units': units, 'urgent': urgent, 'status': status.name};

  factory BloodRequest.fromJson(Map<String, dynamic> value) => BloodRequest(
    id: value['id'] as String, hospital: value['hospital'] as String,
    bloodType: value['bloodType'] as String, units: value['units'] as int,
    urgent: value['urgent'] as bool, status: RequestStatus.values.byName(value['status'] as String));
}

class MessageDraft {
  const MessageDraft({required this.id, required this.donorId, required this.text});
  final String id, donorId, text;
  Map<String, Object?> toJson() => {'id': id, 'donorId': donorId, 'text': text};
  factory MessageDraft.fromJson(Map<String, dynamic> value) => MessageDraft(
    id: value['id'] as String, donorId: value['donorId'] as String, text: value['text'] as String);
}

class AppStore extends ChangeNotifier {
  AppStore({StateStorage? storage}) : _storage = storage;
  final StateStorage? _storage;
  Future<void> _pending = Future<void>.value();
  bool _disposed = false;
  String? storageError;
  String name = 'Maya Lin', area = 'Midtown West', bloodType = 'O+';
  bool available = true, alertsEnabled = true;
  final Set<int> _read = {2, 3};
  final List<BloodRequest> _requests = [
    const BloodRequest(id: 'sample-1', hospital: 'Mercy General', bloodType: 'O-', units: 2, urgent: true),
    const BloodRequest(id: 'sample-2', hospital: 'St. Jude Medical', bloodType: 'B+', units: 1),
    const BloodRequest(id: 'sample-3', hospital: 'St. Jude Medical', bloodType: 'A+', units: 1, status: RequestStatus.completed),
  ];
  final List<MessageDraft> _drafts = [];
  int _sequence = 0;

  static Future<AppStore> load({StateStorage? storage}) async {
    final source = storage ?? DeviceStorage();
    final stored = await source.read();
    final store = AppStore(storage: source);
    if (stored == null) return store;
    final data = jsonDecode(stored) as Map<String, dynamic>;
    if (data['version'] != 1) throw const FormatException('Unsupported saved data');
    store.name = data['name'] as String;
    store.area = data['area'] as String;
    store.bloodType = data['bloodType'] as String;
    store.available = data['available'] as bool;
    store.alertsEnabled = data['alertsEnabled'] as bool;
    store._read..clear()..addAll((data['read'] as List).cast<int>());
    store._requests..clear()..addAll((data['requests'] as List).map((item) => BloodRequest.fromJson(item as Map<String, dynamic>)));
    store._drafts.addAll((data['drafts'] as List).map((item) => MessageDraft.fromJson(item as Map<String, dynamic>)));
    if (store.name.trim().isEmpty || store.name.length > 80 || !donorAreas.contains(store.area) || !bloodTypes.contains(store.bloodType) ||
        store._read.any((index) => index < 0 || index >= 4) ||
        store._requests.any((request) => request.hospital.trim().isEmpty || request.hospital.length > 100 || !bloodTypes.contains(request.bloodType) || request.units < 1 || request.units > 20) ||
        store._drafts.any((draft) => !sampleDonors.any((donor) => donor.id == draft.donorId) || draft.text.trim().isEmpty || draft.text.length > 2000)) {
      throw const FormatException('Invalid saved data');
    }
    return store;
  }

  List<BloodRequest> get requests => List.unmodifiable(_requests);
  List<MessageDraft> get drafts => List.unmodifiable(_drafts);
  int get unreadCount => 4 - _read.length;
  bool isRead(int index) => _read.contains(index);
  int count(RequestStatus status) => _requests.where((request) => request.status == status).length;
  String _nextId() => '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

  void markRead(int index) {
    if (index < 0 || index >= 4 || !_read.add(index)) return;
    _changed();
  }

  void markAllRead() {
    _read.addAll([0, 1, 2, 3]);
    _changed();
  }

  void setAvailable(bool value) {
    available = value;
    _changed();
  }

  void setAlertsEnabled(bool value) {
    alertsEnabled = value;
    _changed();
  }

  void updateProfile({required String name, required String area, required String bloodType}) {
    if (name.trim().isEmpty || name.trim().length > 80 || !donorAreas.contains(area) || !bloodTypes.contains(bloodType)) {
      throw ArgumentError('Invalid profile');
    }
    this.name = name.trim();
    this.area = area;
    this.bloodType = bloodType;
    _changed();
  }

  void addRequest({required String hospital, required String bloodType, required int units, required bool urgent}) {
    if (hospital.trim().isEmpty || hospital.trim().length > 100 || !bloodTypes.contains(bloodType) || units < 1 || units > 20) {
      throw ArgumentError('Invalid request');
    }
    _requests.insert(0, BloodRequest(id: _nextId(), hospital: hospital.trim(), bloodType: bloodType, units: units, urgent: urgent));
    _changed();
  }

  void changeRequestStatus(String id, RequestStatus status) {
    final index = _requests.indexWhere((request) => request.id == id);
    if (index < 0 || _requests[index].status != RequestStatus.active || status == RequestStatus.active) return;
    _requests[index] = _requests[index].withStatus(status);
    _changed();
  }

  String saveDraft(String donorId, String text, {String? id}) {
    if (!sampleDonors.any((donor) => donor.id == donorId) || text.trim().isEmpty || text.trim().length > 2000) {
      throw ArgumentError('Invalid message');
    }
    final draft = MessageDraft(id: id ?? _nextId(), donorId: donorId, text: text.trim());
    final index = _drafts.indexWhere((item) => item.id == draft.id);
    if (index < 0) {
      _drafts.insert(0, draft);
    } else {
      _drafts[index] = draft;
    }
    _changed();
    return draft.id;
  }

  void deleteDraft(String id) {
    _drafts.removeWhere((draft) => draft.id == id);
    _changed();
  }

  Future<void> flush() => _pending;
  void retrySave() => _changed();

  void _changed() {
    final snapshot = jsonEncode({'version': 1, 'name': name, 'area': area,
      'bloodType': bloodType, 'available': available, 'alertsEnabled': alertsEnabled,
      'read': _read.toList(), 'requests': _requests.map((request) => request.toJson()).toList(),
      'drafts': _drafts.map((draft) => draft.toJson()).toList()});
    _pending = _pending.then((_) async {
      try {
        await _storage?.write(snapshot);
        storageError = null;
      } catch (_) {
        storageError = 'Device save failed. Your changes are still in memory. Tap Retry.';
      }
      if (!_disposed) notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child}) : super(notifier: store);
  static AppStore of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
