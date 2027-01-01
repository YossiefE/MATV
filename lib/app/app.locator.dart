import 'package:matv_app/modules/_common/services/guest_tv_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:matv_app/modules/_common/services/localization_service_service.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:stacked_shared/stacked_shared.dart';

final locator = StackedLocator.instance;

Future<void> setupLocator({
  String? environment,
  EnvironmentFilter? environmentFilter,
}) async {
  locator.registerEnvironment(
    environment: environment,
    environmentFilter: environmentFilter,
  );

  // Core Stacked services (same pattern as cndroidPOS)
  locator.registerLazySingleton(() => BottomSheetService());
  locator.registerLazySingleton(() => DialogService());
  locator.registerLazySingleton(() => NavigationService());

  // Guest TV domain services
  locator.registerLazySingleton(() => GuestTvService());
  locator.registerLazySingleton(() => LocalStorageService());
  locator.registerLazySingleton(() => LocalizationService());
}
