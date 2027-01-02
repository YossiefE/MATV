import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matv_app/app/app.dialogs.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
import 'package:matv_app/core/config/app.config.dart';
import 'package:matv_app/main.dart';
import 'package:matv_app/modules/_common/services/device_info_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:matv_app/modules/_common/services/localization_service_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDeviceInfoService extends DeviceInfoService {
  @override
  Future<String> getDeviceImei() async => 'df8a27c6f0ca3305';
}

Future<void> _pumpThroughStartup(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
  await tester.pumpAndSettle();
}

void main() {
  Future<void> initTestApp(Map<String, Object> initialPrefs) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues(initialPrefs);
    await locator.reset();
    await setupLocator();
    locator.unregister<DeviceInfoService>();
    locator.registerLazySingleton<DeviceInfoService>(
      () => _FakeDeviceInfoService(),
    );
    await locator<LocalizationService>().load(const Locale('en'));
    setupDialogUi();
  }

  tearDown(() async {
    await locator.reset();
  });

  testWidgets('Redirects to ServerConfiguration when IP/Port not saved',
      (WidgetTester tester) async {
    await initTestApp({});

    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = AppStateProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppStateProvider>.value(
        value: appState,
        child: MainApp(key: UniqueKey()),
      ),
    );
    await _pumpThroughStartup(tester);

    expect(appState.isServerConfigured, isFalse);
    expect(find.text('Server Configuration'), findsOneWidget);
    expect(find.text('IP and Port not found'), findsOneWidget);
    expect(find.text('Server Parameters'), findsOneWidget);
    expect(find.byKey(const Key('serverIpField')), findsOneWidget);
    expect(find.byKey(const Key('serverPortField')), findsOneWidget);
    expect(find.byKey(const Key('serverStartButton')), findsOneWidget);
    expect(find.text('IMEI:'), findsOneWidget);
    expect(find.text('df8a27c6f0ca3305'), findsOneWidget);
  });

  testWidgets(
      'Opens HomeView when server config exists, toggles Amharic/Dark, and logs out to ServerConfiguration',
      (WidgetTester tester) async {
    await initTestApp({
      AppConfig.kspServerIp: '196.189.21.64',
      AppConfig.kspServerPort: '1000',
      AppConfig.kspServerBaseUrl: 'http://196.189.21.64:1000',
    });

    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = AppStateProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppStateProvider>.value(
        value: appState,
        child: MainApp(key: UniqueKey()),
      ),
    );
    await _pumpThroughStartup(tester);

    // Server config loaded & HomeView opened
    expect(appState.isServerConfigured, isTrue);
    expect(appState.serverIp, '196.189.21.64');
    expect(appState.serverPort, '1000');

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

    // Toggle to Amharic
    await tester.tap(find.byKey(const Key('languageToggleButton')));
    await tester.pumpAndSettle();

    expect(find.text('ራስ ሆቴል  ·  ሐረር'), findsOneWidget);
    expect(find.text('እንኳን ደህና መጡ፣ Ms. Hana'), findsOneWidget);

    // Toggle to Dark theme
    await tester.tap(find.byKey(const Key('themeToggleButton')));
    await tester.pumpAndSettle();

    expect(appState.themeMode, ThemeMode.dark);
    expect(appState.isDark, isTrue);

    // Tap Logout -> confirm -> clears storage/state -> redirects to ServerConfigView
    await tester.tap(find.byKey(const Key('logoutButton')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ውጣ').last);
    await tester.pumpAndSettle();

    expect(appState.isServerConfigured, isFalse);
    expect(locator<LocalStorageService>().hasServerConfig, isFalse);
    expect(find.text('የሰርቨር ቅንብር'), findsOneWidget);
  });
}
