import 'dart:async';

import 'package:drop1/screens/home_screen.dart';
import 'package:drop1/features/blood_requests/models/blood_request_model.dart';
import 'package:drop1/features/donors/models/donor_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Unconfirmed locations stay off the map and out of writes', () {
    final fields = {'latitude': 30.0, 'longitude': 31.2};
    final legacy = DonorModel.fromMap(fields, 'd');
    expect(legacy.sharesLocation, false);
    expect(legacy.toMap().containsKey('latitude'), false);
    expect(
      DonorModel.fromMap({
        ...fields,
        'locationPermission': true,
      }, 'd').sharesLocation,
      true,
    );
    expect(
      DonorModel.fromMap({
        ...fields,
        'locationPermission': true,
        'longitude': 190,
      }, 'd').sharesLocation,
      false,
    );
  });
  testWidgets('Request feed follows updates, empty results and errors', (
    tester,
  ) async {
    final stream = StreamController<List<BloodRequestModel>>();
    addTearDown(stream.close);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RecentRequests(requests: stream.stream)),
      ),
    );
    stream.add([]);
    await tester.pumpAndSettle();
    expect(find.text('No requests yet.'), findsOneWidget);
    stream.add([
      BloodRequestModel(
        patientName: 'Private',
        hospital: 'Hospital',
        bloodType: 'A+',
        units: 2,
        urgency: 'Routine',
        neededAt: DateTime(2027),
        phone: '123',
      ),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Hospital'), findsOneWidget);
    expect(find.text('Private'), findsNothing);
    stream.addError(Exception('denied'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load'), findsOneWidget);
    expect(find.text('Hospital'), findsNothing);
  });
}
