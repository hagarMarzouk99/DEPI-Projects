import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:blood_donation_final_project/data/app_store.dart';

class MemoryStorage implements StateStorage {
  String? value;
  bool fail = false;
  final List<String> writes = [];
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async {
    await Future<void>.delayed(Duration.zero);
    if (fail) throw StateError('Disk unavailable');
    this.value = value;
    writes.add(value);
  }
}

void main() {
  test('Filters combine blood type, area and distance and allow empty results', () {
    expect(filterDonors().length, 3);
    expect(filterDonors(bloodType: 'O-').single.id, 'elena');
    expect(filterDonors(area: 'Chelsea').single.id, 'priya');
    expect(filterDonors(maxDistanceKm: 1).single.id, 'elena');
    expect(filterDonors(bloodType: 'O-', area: 'Chelsea'), isEmpty);
    expect(filterDonors(bloodType: 'O+', maxDistanceKm: 1), isEmpty);
    expect(filterDonors(bloodType: 'AB-'), isEmpty);
  });

  test('Request status and counters follow the actual records', () async {
    final store = AppStore();
    addTearDown(store.dispose);
    expect(store.count(RequestStatus.completed), 1);
    expect(store.count(RequestStatus.cancelled), 0);
    store.addRequest(hospital: '  Cairo Center  ', bloodType: 'AB+', units: 3, urgent: true);
    final request = store.requests.first;
    expect(request.hospital, 'Cairo Center');
    expect(store.count(RequestStatus.active), 3);
    store.changeRequestStatus(request.id, RequestStatus.completed);
    expect(store.count(RequestStatus.active), 2);
    expect(store.count(RequestStatus.completed), 2);
    store.changeRequestStatus(request.id, RequestStatus.cancelled);
    expect(store.count(RequestStatus.cancelled), 0);
    store.changeRequestStatus('sample-1', RequestStatus.cancelled);
    expect(store.count(RequestStatus.cancelled), 1);
    await store.flush();
  });

  test('Invalid form values cannot enter the store', () {
    final store = AppStore();
    addTearDown(store.dispose);
    for (final units in [0, 21]) {
      expect(() => store.addRequest(hospital: 'Center', bloodType: 'O-', units: units, urgent: false), throwsArgumentError);
    }
    expect(() => store.addRequest(hospital: ' ', bloodType: 'O-', units: 1, urgent: false), throwsArgumentError);
    expect(() => store.updateProfile(name: ' ', area: 'Chelsea', bloodType: 'A+'), throwsArgumentError);
    expect(() => store.saveDraft('missing', 'Hello'), throwsArgumentError);
    expect(() => store.saveDraft('elena', ' '), throwsArgumentError);
    expect(store.requests.length, 3);
    expect(store.drafts, isEmpty);
  });

  test('Device storage restores profile requests unread status settings and drafts', () async {
    final storage = MemoryStorage();
    final store = await AppStore.load(storage: storage);
    addTearDown(store.dispose);
    store.updateProfile(name: 'Ahmed Ali', area: 'Chelsea', bloodType: 'AB+');
    store.setAvailable(false);
    store.setAlertsEnabled(false);
    store.markAllRead();
    store.addRequest(hospital: 'Cairo Center', bloodType: 'B-', units: 4, urgent: false);
    store.changeRequestStatus('sample-1', RequestStatus.cancelled);
    store.saveDraft('elena', 'Hello Elena');
    await store.flush();

    final restored = await AppStore.load(storage: storage);
    addTearDown(restored.dispose);
    expect(restored.name, 'Ahmed Ali');
    expect(restored.area, 'Chelsea');
    expect(restored.bloodType, 'AB+');
    expect(restored.available, isFalse);
    expect(restored.alertsEnabled, isFalse);
    expect(restored.unreadCount, 0);
    expect(restored.requests.first.hospital, 'Cairo Center');
    expect(restored.requests.first.units, 4);
    expect(restored.count(RequestStatus.cancelled), 1);
    expect(restored.drafts.single.text, 'Hello Elena');
  });

  test('Rapid changes are saved in order with the newest state last', () async {
    final storage = MemoryStorage();
    final store = AppStore(storage: storage);
    addTearDown(store.dispose);
    store.setAvailable(false);
    store.setAvailable(true);
    store.markRead(0);
    store.markAllRead();
    await store.flush();
    expect(storage.writes.length, 4);
    final restored = await AppStore.load(storage: storage);
    addTearDown(restored.dispose);
    expect(restored.available, isTrue);
    expect(restored.unreadCount, 0);
  });

  test('Failed saves keep changes in memory and recover on retry', () async {
    final storage = MemoryStorage()..fail = true;
    final store = AppStore(storage: storage);
    addTearDown(store.dispose);
    store.setAvailable(false);
    await store.flush();
    expect(store.storageError, isNotNull);
    expect(store.available, isFalse);
    expect(storage.value, isNull);
    storage.fail = false;
    store.retrySave();
    await store.flush();
    expect(store.storageError, isNull);
    expect(jsonDecode(storage.value!)['available'], isFalse);
  });

  test('Invalid saved data is rejected without overwriting it', () async {
    final storage = MemoryStorage()..value = '{broken';
    await expectLater(AppStore.load(storage: storage), throwsFormatException);
    expect(storage.value, '{broken');
    expect(storage.writes, isEmpty);
  });

  test('Editing and deleting drafts does not duplicate messages', () async {
    final store = AppStore();
    addTearDown(store.dispose);
    final id = store.saveDraft('elena', 'Hello');
    store.saveDraft('elena', 'Updated message', id: id);
    expect(store.drafts.single.text, 'Updated message');
    store.deleteDraft(id);
    expect(store.drafts, isEmpty);
    store.markRead(99);
    expect(store.unreadCount, 2);
    await store.flush();
  });
}
