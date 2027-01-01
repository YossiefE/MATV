import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:matv_app/app/app.dialogs.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/app/app.router.dart';
import 'package:matv_app/app/constants/colors.constant.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
import 'package:matv_app/core/config/app.config.dart';
import 'package:provider/provider.dart';
import 'package:stacked_services/stacked_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enforce landscape orientation suited for hotel TV boxes
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await _initConfigs();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppStateProvider>(
          create: (_) => AppStateProvider(),
        ),
      ],
      child: const MainApp(),
    ),
  );
}

Future<void> _initConfigs() async {
  await setupLocator();
  setupDialogUi();
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      initialRoute: Routes.homeView,
      onGenerateRoute: StackedRouter().onGenerateRoute,
      navigatorKey: StackedService.navigatorKey,
      navigatorObservers: [
        StackedService.routeObserver,
      ],
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kcTvBgDeep,
        colorScheme: const ColorScheme.dark(
          primary: kcBrandGold,
          onPrimary: kcDarkIconOnGold,
          secondary: kcBrandTeal,
          tertiary: kcBrandPurple,
          surface: kcTvBgCanvas,
          onSurface: kcTextPrimary,
          error: kcAlertRed,
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
    );
  }
}
