import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blood_donation_final_project/data/app_store.dart';
import 'package:blood_donation_final_project/screens/lifedrop_screens.dart';

class SampleTileProvider extends TileProvider {
  bool fail = false;
  final image = MemoryImage(base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII='));

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
    fail ? MemoryImage(Uint8List(0)) : image;
}

void main() {
  testWidgets('Map uses geographic donor positions and updates filtered markers', (tester) async {
    final provider = SampleTileProvider();
    Future<void> show(List<Donor> donors) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: DonorMapPreview(donors: donors, tileProvider: provider))));
      await tester.pumpAndSettle();
    }

    await show(sampleDonors);
    final markers = tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers;
    expect(markers.length, sampleDonors.length);
    for (var index = 0; index < markers.length; index++) {
      expect(markers[index].point.latitude, sampleDonors[index].latitude);
      expect(markers[index].point.longitude, sampleDonors[index].longitude);
    }
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    final before = MapController.of(tester.element(find.byType(MarkerLayer))).camera.center;
    await tester.drag(find.byType(FlutterMap), const Offset(70, 30));
    await tester.pumpAndSettle();
    expect(MapController.of(tester.element(find.byType(MarkerLayer))).camera.center, isNot(before));
    await show([sampleDonors.first]);
    expect(tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers.length, 1);
    expect(find.byKey(const ValueKey('map-marcus')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Failed tiles show retry and recover without overflow at large text', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final provider = SampleTileProvider()..fail = true;
    await tester.pumpWidget(MaterialApp(home: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2)),
      child: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16),
        child: DonorMapPreview(tileProvider: provider))))));
    await tester.pumpAndSettle();
    expect(find.text('Retry map'), findsOneWidget);
    expect(find.byKey(const ValueKey('map-elena')), findsOneWidget);
    provider.fail = false;
    await tester.ensureVisible(find.text('Retry map'));
    await tester.tap(find.text('Retry map'));
    await tester.pumpAndSettle();
    expect(find.text('Retry map'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
