import 'package:flutter/material.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/app/app.router.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
import 'package:matv_app/modules/_common/services/company_auth_service.dart';
import 'package:matv_app/modules/_common/services/device_info_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:provider/provider.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

/// Checks persisted company server parameters (IP, Port, Base URL) on launch.
/// - If present: hydrates [AppStateProvider] & [CompanyAuthService], then opens [Routes.homeView].
/// - If missing: routes to [Routes.serverConfigView] for server parameter authentication.
class StartupViewModel extends BaseViewModel {
  final BuildContext context;

  StartupViewModel({required this.context});

  final _navigationService = locator<NavigationService>();
  final _localStorageService = locator<LocalStorageService>();
  final _deviceInfoService = locator<DeviceInfoService>();
  final _companyAuthService = locator<CompanyAuthService>();

  static bool _isStarting = false;

  Future<void> runStartupLogic() async {
    if (_isStarting) return;
    _isStarting = true;

    try {
      final imei = await _deviceInfoService.getDeviceImei();
      await _localStorageService.setDeviceImei(imei);

      if (!context.mounted) return;
      final appState = context.read<AppStateProvider>();
      appState.setDeviceImei(imei);

      // Brief branded transition so the startup view renders smoothly.
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!context.mounted) return;

      if (_localStorageService.hasServerConfig) {
        final ip = _localStorageService.serverIp!;
        final port = _localStorageService.serverPort!;
        final baseUrl = _localStorageService.baseUrl!;
        final companyName = _localStorageService.companyName ?? '';
        final companyCity = _localStorageService.companyCity ?? '';

        _companyAuthService.setBaseUrl(baseUrl);
        appState.setServerConfig(
          ip: ip,
          port: port,
          baseUrl: baseUrl,
          imei: imei,
          companyName: companyName,
          companyCity: companyCity,
        );
        appState.setGatewayConnected(true);

        await _navigationService.replaceWith(Routes.homeView);
      } else {
        appState.clearServerConfig();
        await _navigationService.replaceWith(Routes.serverConfigView);
      }
    } finally {
      _isStarting = false;
    }
  }
}
