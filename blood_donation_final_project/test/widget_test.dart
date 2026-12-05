import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blood_donation_final_project/main.dart';
import 'package:blood_donation_final_project/data/app_store.dart';
import 'package:blood_donation_final_project/screens/lifedrop_screens.dart';
import 'package:blood_donation_final_project/widgets/lifedrop_widgets.dart';

void main() {
  testWidgets('Home action cards fit large text on a compact phone', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Scaffold(body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: HomeActionCard(
            icon: Icons.emergency,
            title: 'Emergency Blood Request',
            subtitle: 'Alert nearby donors now',
            primary: true,
            onTap: () {},
          ),
        )),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Blood Request'), findsOneWidget);
    expect(find.text('Alert nearby donors now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LifeDrop tabs remain usable without overflow on a compact phone', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = AppStore();
    addTearDown(store.dispose);
    await tester.pumpWidget(LifeDropApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Emergency Blood Request'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('nav-find-donors')));
    await tester.pumpAndSettle();
    expect(find.text('Nearby Donors'), findsOneWidget);
    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();
    expect(find.byType(DonorMapPreview), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('nav-my-requests')));
    await tester.pumpAndSettle();
    expect(find.text('Mercy General'), findsOneWidget);
    await tester.tap(find.text('Cancelled (0)'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled requests will appear here.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('nav-notifications')));
    await tester.pumpAndSettle();
    expect(find.text('2 unread alerts'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('nav-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Maya Lin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
