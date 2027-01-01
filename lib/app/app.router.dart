import 'package:flutter/material.dart';
import 'package:matv_app/modules/home/view/home_view.dart';

/// Route names & router mirroring `cndroidPOS/lib/app/app.router.dart`.
abstract class Routes {
  static const homeView = '/home-view';
}

class StackedRouter {
  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.homeView:
      case '/':
      default:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const HomeView(),
          settings: settings,
        );
    }
  }
}
