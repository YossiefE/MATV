import 'package:matv_app/modules/_common/dialogs/tv_feature_dialog.dart';
import 'package:matv_app/modules/_common/services/guest_tv_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:matv_app/modules/_common/services/localization_service_service.dart';
import 'package:matv_app/modules/home/view/home_view.dart';
import 'package:stacked/stacked_annotations.dart';
import 'package:stacked_services/stacked_services.dart';

/// Stacked app configuration mirroring `cndroidPOS/lib/app/app.dart`.
@StackedApp(
  routes: [
    MaterialRoute(page: HomeView, initial: true),
  ],
  dependencies: [
    LazySingleton(classType: BottomSheetService),
    LazySingleton(classType: DialogService),
    LazySingleton(classType: NavigationService),
    LazySingleton(classType: GuestTvService),
    LazySingleton(classType: LocalStorageService),
    LazySingleton(classType: LocalizationService),
  ],
  dialogs: [
    StackedDialog(classType: TvFeatureDialog),
  ],
)
class App {}
