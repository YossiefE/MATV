import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matv_app/app/app.dialogs.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
import 'package:matv_app/main.dart';
import 'package:matv_app/modules/_common/services/localization_service_service.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await setupLocator();
    await locator<LocalizationService>().load(const Locale('en'));
    setupDialogUi();
  });

  tearDownAll(() async {
    await locator.reset();
  });

  testWidgets('Defaults to Light theme, renders Slide 11, and toggles Amharic/Dark',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = AppStateProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppStateProvider>.value(
        value: appState,
        child: const MainApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Default theme is Light
    expect(appState.themeMode, ThemeMode.light);
    expect(appState.isDark, isFalse);

    // English Slide 11 assertions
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

    // Toggle to Amharic
    await tester.tap(find.byKey(const Key('languageToggleButton')));
    await tester.pumpAndSettle();

    expect(find.text('ራስ ሆቴል  ·  ሐረር'), findsOneWidget);
    expect(find.text('እንኳን ደህና መጡ፣ Ms. Hana'), findsOneWidget);
    expect(find.text('ቀጥታ ቲቪ'), findsOneWidget);
    expect(find.text('የሆቴል መመሪያ'), findsOneWidget);
    expect(find.text('መልዕክቶች'), findsOneWidget);

    // Toggle to Dark theme
    await tester.tap(find.byKey(const Key('themeToggleButton')));
    await tester.pumpAndSettle();

    expect(appState.themeMode, ThemeMode.dark);
    expect(appState.isDark, isTrue);
  });
}
