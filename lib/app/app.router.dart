import 'package:flutter/material.dart';
import 'package:matv_app/modules/auth/view/server_config_view.dart';
import 'package:matv_app/modules/home/view/home_view.dart';
import 'package:matv_app/modules/startup/view/startup_view.dart';

/// Route names & router mirroring `cndroidPOS/lib/app/app.router.dart`.
abstract class Routes {
  static const startupView = '/startup-view';
  static const serverConfigView = '/server-config-view';
  static const homeView = '/home-view';
}

class StackedRouter {
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.serverConfigView:
        final openedFromSettings = settings.arguments is bool
            ? settings.arguments as bool
            : false;
        return MaterialPageRoute<dynamic>(
          builder: (_) => ServerConfigView(
            openedFromSettings: openedFromSettings,
          ),
          settings: settings,
        );
      case Routes.homeView:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const HomeView(),
          settings: settings,
        );
      case Routes.startupView:
      case '/':
      default:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const StartupView(),
          settings: settings,
        );
    }
  }
}
