import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matv_app/app/app.dialogs.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
import 'package:matv_app/main.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    await setupLocator();
    setupDialogUi();
  });

  tearDownAll(() async {
    await locator.reset();
  });

  testWidgets('Renders Slide 11 Ras Hotel Guest TV home screen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppStateProvider>(
            create: (_) => AppStateProvider(),
          ),
        ],
        child: const MainApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RAS HOTEL  ·  HARAR'), findsOneWidget);
    expect(find.text('Room 101'), findsOneWidget);
    expect(find.text('19:42'), findsOneWidget);
    expect(find.text('Welcome, Ms. Hana'), findsOneWidget);
    expect(find.text('We hope you enjoy your stay in Harar.'), findsOneWidget);
    expect(find.text('Live TV'), findsOneWidget);
    expect(find.text('Hotel guide'), findsOneWidget);
    expect(find.text('Restaurant'), findsOneWidget);
    expect(find.text('Room service'), findsOneWidget);
    expect(find.text('My bill'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(
      find.text('Hotel announcements and front-desk messages appear here'),
      findsOneWidget,
    );
  });
}
