import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blood_donation_final_project/data/app_store.dart';
import 'package:blood_donation_final_project/main.dart';

Future<AppStore> openApp(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(320, 720);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final store = AppStore();
  addTearDown(store.dispose);
  await tester.pumpWidget(LifeDropApp(store: store));
  await tester.pumpAndSettle();
  return store;
}

Future<void> tab(WidgetTester tester, String name) async {
  await tester.tap(find.byKey(ValueKey('nav-$name')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Filters update donor cards markers counts and the empty state', (tester) async {
    await openApp(tester);
    await tab(tester, 'find-donors');
    expect(find.byKey(const ValueKey('donor-marcus')), findsOneWidget);
    await tester.tap(find.text('Blood Type: All'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.widgetWithText(ListTile, 'O-')));
    await tester.pumpAndSettle();
    expect(find.text('1 results'), findsOneWidget);
    expect(find.byKey(const ValueKey('donor-marcus')), findsNothing);
    expect(find.byKey(const ValueKey('map-marcus')), findsNothing);
    await tester.tap(find.text('Area: All'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(BottomSheet), matching: find.widgetWithText(ListTile, 'Chelsea')));
    await tester.pumpAndSettle();
    expect(find.text('0 results'), findsOneWidget);
    expect(find.textContaining('No donors match'), findsOneWidget);
    await tester.tap(find.text('Reset filters'));
    await tester.pumpAndSettle();
    expect(find.text('3 results'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Request form validates saves and can move a request to completed', (tester) async {
    final store = await openApp(tester);
    await tab(tester, 'my-requests');
    await tester.tap(find.text('New Request'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save request draft'));
    await tester.tap(find.text('Save request draft'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the hospital name'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Hospital or medical center'), 'Cairo Center');
    await tester.enterText(find.widgetWithText(TextFormField, 'Units (1–20)'), '0');
    await tester.ensureVisible(find.text('Save request draft'));
    await tester.tap(find.text('Save request draft'));
    await tester.pumpAndSettle();
    expect(find.text('Enter 1 to 20 units'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Units (1–20)'), '3');
    await tester.ensureVisible(find.text('Save request draft'));
    await tester.tap(find.text('Save request draft'));
    await tester.pumpAndSettle();
    expect(find.text('Active (3)'), findsOneWidget);
    expect(find.text('Cairo Center'), findsOneWidget);
    expect(store.requests.first.units, 3);
    await tester.tap(find.text('Cairo Center'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark completed'));
    await tester.pumpAndSettle();
    expect(find.text('O- blood · 3 units · completed'), findsOneWidget);
    Navigator.of(tester.element(find.text('Cairo Center').last)).pop();
    await tester.pumpAndSettle();
    expect(find.text('Active (2)'), findsOneWidget);
    await tester.tap(find.text('Completed (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Cairo Center'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reading alerts updates the badge on the home screen', (tester) async {
    await openApp(tester);
    expect(tester.widget<Badge>(find.byKey(const ValueKey('unread-badge'))).isLabelVisible, isTrue);
    await tab(tester, 'notifications');
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);
    await tab(tester, 'home');
    expect(tester.widget<Badge>(find.byKey(const ValueKey('unread-badge'))).isLabelVisible, isFalse);
  });

  testWidgets('Emergency shortcut shows a new draft even after browsing cancelled requests', (tester) async {
    await openApp(tester);
    await tab(tester, 'my-requests');
    await tester.tap(find.text('Cancelled (0)'));
    await tester.pumpAndSettle();
    await tab(tester, 'home');
    await tester.tap(find.text('Emergency Blood Request'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Hospital or medical center'), 'Emergency Center');
    await tester.ensureVisible(find.text('Save request draft'));
    await tester.tap(find.text('Save request draft'));
    await tester.pumpAndSettle();
    expect(find.text('Emergency Center'), findsOneWidget);
    expect(find.text('Active (3)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Editing the profile updates the home greeting and area', (tester) async {
    final store = await openApp(tester);
    await tab(tester, 'profile');
    await tester.ensureVisible(find.text('Edit Donor Profile'));
    await tester.tap(find.text('Edit Donor Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Full name'), 'Ahmed Ali');
    await tester.ensureVisible(find.text('Save profile'));
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    expect(find.text('Ahmed Ali'), findsOneWidget);
    expect(store.name, 'Ahmed Ali');
    await tab(tester, 'home');
    expect(find.text('Hello, Ahmed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Donor details can save a local message draft', (tester) async {
    final store = await openApp(tester);
    await tab(tester, 'find-donors');
    await tester.tap(find.byKey(const ValueKey('map-elena')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Draft message'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Hello Elena, can we discuss donation?');
    await tester.ensureVisible(find.text('Save message draft'));
    await tester.tap(find.text('Save message draft'));
    await tester.pumpAndSettle();
    expect(store.drafts.single.donorId, 'elena');
    await tab(tester, 'profile');
    await tester.ensureVisible(find.text('Donor Messages'));
    await tester.tap(find.text('Donor Messages'));
    await tester.pumpAndSettle();
    expect(find.text('Hello Elena, can we discuss donation?'), findsOneWidget);
    await tester.tap(find.text('Hello Elena, can we discuss donation?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Updated local message');
    await tester.ensureVisible(find.text('Save message draft'));
    await tester.tap(find.text('Save message draft'));
    await tester.pumpAndSettle();
    expect(store.drafts.single.text, 'Updated local message');
    await tester.tap(find.byTooltip('Delete draft'));
    await tester.pumpAndSettle();
    expect(store.drafts, isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.drafts.single.text, 'Updated local message');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Availability and badge settings update shared state', (tester) async {
    final store = await openApp(tester);
    await tab(tester, 'profile');
    await tester.ensureVisible(find.byType(SwitchListTile));
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(store.available, isFalse);
    await tester.ensureVisible(find.text('Preferences & Settings'));
    await tester.tap(find.text('Preferences & Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(store.alertsEnabled, isFalse);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tab(tester, 'home');
    expect(tester.widget<Badge>(find.byKey(const ValueKey('unread-badge'))).isLabelVisible, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cancelling a request moves it to the cancelled tab', (tester) async {
    final store = await openApp(tester);
    await tab(tester, 'my-requests');
    await tester.tap(find.text('Mercy General'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel request'));
    await tester.pumpAndSettle();
    expect(store.count(RequestStatus.cancelled), 1);
    Navigator.of(tester.element(find.text('Mercy General').last)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelled (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Mercy General'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('All tabs fit a compact phone with text doubled', (tester) async {
    await openApp(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    for (final name in ['find-donors', 'my-requests', 'notifications', 'profile']) {
      await tab(tester, name);
      expect(tester.takeException(), isNull, reason: name);
    }
  });
}
