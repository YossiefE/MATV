import 'package:matv_app/modules/_common/dialogs/tv_feature_dialog.dart';
import 'package:matv_app/modules/_common/services/company_auth_service.dart';
import 'package:matv_app/modules/_common/services/device_info_service.dart';
import 'package:matv_app/modules/_common/services/guest_tv_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:matv_app/modules/_common/services/localization_service_service.dart';
import 'package:matv_app/modules/auth/view/server_config_view.dart';
import 'package:matv_app/modules/home/view/home_view.dart';
import 'package:matv_app/modules/startup/view/startup_view.dart';
import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';

/// Stacked app configuration mirroring `cndroidPOS/lib/app/app.dart`.
@StackedApp(
  routes: [
    MaterialRoute(page: StartupView, initial: true),
    MaterialRoute(page: ServerConfigView),
    MaterialRoute(page: HomeView),
  ],
  dependencies: [
    LazySingleton(classType: BottomSheetService),
    LazySingleton(classType: DialogService),
    LazySingleton(classType: NavigationService),
    LazySingleton(classType: DeviceInfoService),
    LazySingleton(classType: CompanyAuthService),
    LazySingleton(classType: GuestTvService),
    LazySingleton(classType: LocalStorageService),
    LazySingleton(classType: LocalizationService),
  ],
  dialogs: [
    StackedDialog(classType: TvFeatureDialog),
  ],
)
class App {}
