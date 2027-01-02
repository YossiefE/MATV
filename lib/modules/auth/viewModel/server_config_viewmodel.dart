import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/app/app.router.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
import 'package:matv_app/modules/_common/services/company_auth_service.dart';
import 'package:matv_app/modules/_common/services/device_info_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:provider/provider.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

/// ViewModel handling Server Parameters input, validation, IMEI copy,
/// connection testing, and company API authentication via [CompanyAuthService].
class ServerConfigViewModel extends BaseViewModel {
  final BuildContext context;
  final bool openedFromSettings;

  ServerConfigViewModel({
    required this.context,
    this.openedFromSettings = false,
  });

  final _localStorageService = locator<LocalStorageService>();
  final _companyAuthService = locator<CompanyAuthService>();
  final _deviceInfoService = locator<DeviceInfoService>();
  final _navigationService = locator<NavigationService>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController serverIpController = TextEditingController();
  final TextEditingController serverPortController = TextEditingController();

  final FocusNode serverIpFocus = FocusNode();
  final FocusNode serverPortFocus = FocusNode();

  String _imei = '';
  bool _isTesting = false;
  bool _isAuthenticating = false;
  bool _imeiCopied = false;
  bool? _lastProbeSuccess;
  String? _statusMessage;

  String get imei => _imei;
  bool get isTesting => _isTesting;
  bool get isAuthenticating => _isAuthenticating;
  bool get isWorking => _isTesting || _isAuthenticating;
  bool get imeiCopied => _imeiCopied;
  bool? get lastProbeSuccess => _lastProbeSuccess;
  String? get statusMessage => _statusMessage;
  bool get hasExistingConfig => _localStorageService.hasServerConfig;
  bool get canGoBack => openedFromSettings && hasExistingConfig;

  String get previewUrl {
    final host = LocalStorageService.stripSchemeAndPath(serverIpController.text);
    final port = serverPortController.text.trim();
    if (host.isEmpty) return 'http://<server-ip>:<port>';
    final scheme = serverIpController.text.trim().startsWith('https://')
        ? 'https://'
        : 'http://';
    return port.isNotEmpty ? '$scheme$host:$port' : '$scheme$host';
  }

  String get displayLabel {
    final host = LocalStorageService.stripSchemeAndPath(serverIpController.text);
    final port = serverPortController.text.trim();
    if (host.isEmpty) return '';
    return port.isNotEmpty ? '$host:$port' : host;
  }

  Future<void> setUp() async {
    _imei = _localStorageService.deviceImei?.trim() ?? '';
    if (_imei.isEmpty) {
      _imei = await _deviceInfoService.getDeviceImei();
      await _localStorageService.setDeviceImei(_imei);
    }

    if (context.mounted) {
      context.read<AppStateProvider>().setDeviceImei(_imei);
    }

    // Pre-fill saved values when editing an existing server configuration.
    if (_localStorageService.serverIp?.isNotEmpty ?? false) {
      serverIpController.text = _localStorageService.serverIp!;
    }
    if (_localStorageService.serverPort?.isNotEmpty ?? false) {
      serverPortController.text = _localStorageService.serverPort!;
    }

    serverIpController.addListener(_onInputChanged);
    serverPortController.addListener(_onInputChanged);
    notifyListeners();
  }

  void _onInputChanged() {
    if (_statusMessage != null || _lastProbeSuccess != null) {
      _statusMessage = null;
      _lastProbeSuccess = null;
    }
    notifyListeners();
  }

  String? validateServerIp(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Please enter the server IP.';
    }
    final host = LocalStorageService.stripSchemeAndPath(raw);
    if (!_isValidHostOrIp(host)) {
      return 'Enter a valid IP address or host (e.g. 196.189.21.64).';
    }
    return null;
  }

  String? validateServerPort(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) {
      return 'Please enter the server port.';
    }
    final port = int.tryParse(raw);
    if (port == null || port < 1 || port > 65535) {
      return 'Port must be between 1 and 65535.';
    }
    return null;
  }

  bool _isValidHostOrIp(String input) {
    if (input.isEmpty) return false;
    final ipv4Regex = RegExp(
      r'^(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])\.(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])\.(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])\.(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])$',
    );
    final hostRegex = RegExp(
      r'^([a-zA-Z0-9-]+)(\.[a-zA-Z0-9-]+)*$',
    );
    return ipv4Regex.hasMatch(input) || hostRegex.hasMatch(input);
  }

  Future<void> copyImei() async {
    if (_imei.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _imei));
    _imeiCopied = true;
    notifyListeners();

    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('IMEI copied to clipboard'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
    }

    await Future<void>.delayed(const Duration(seconds: 2));
    _imeiCopied = false;
    notifyListeners();
  }

  Future<void> testConnection() async {
    if (isWorking) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(formKey.currentState?.validate() ?? false)) return;

    final baseUrl = LocalStorageService.buildBaseUrl(
      rawHost: serverIpController.text,
      rawPort: serverPortController.text,
    );
    if (baseUrl == null) {
      _lastProbeSuccess = false;
      _statusMessage = 'Please enter a valid server IP and port.';
      notifyListeners();
      return;
    }

    _isTesting = true;
    _lastProbeSuccess = null;
    _statusMessage = 'Checking connection to $displayLabel...';
    notifyListeners();

    try {
      final result = await _companyAuthService.authenticateServer(
        baseUrl: baseUrl,
        imei: _imei,
        displayLabel: displayLabel,
        requireDeviceRegistered: false,
      );
      _lastProbeSuccess = result.success;
      _statusMessage = result.message;
    } finally {
      _isTesting = false;
      notifyListeners();
    }
  }

  Future<void> onStart() async {
    if (isWorking) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(formKey.currentState?.validate() ?? false)) return;

    final baseUrl = LocalStorageService.buildBaseUrl(
      rawHost: serverIpController.text,
      rawPort: serverPortController.text,
    );
    if (baseUrl == null) {
      _lastProbeSuccess = false;
      _statusMessage = 'Please enter a valid server IP and port.';
      notifyListeners();
      return;
    }

    final cleanIp =
        LocalStorageService.stripSchemeAndPath(serverIpController.text);
    final cleanPort = serverPortController.text.trim();

    _isAuthenticating = true;
    _lastProbeSuccess = null;
    _statusMessage = 'Verifying server and device IMEI at $displayLabel...';
    notifyListeners();

    try {
      final result = await _companyAuthService.authenticateServer(
        baseUrl: baseUrl,
        imei: _imei,
        displayLabel: displayLabel,
        requireDeviceRegistered: true,
      );

      if (!result.success) {
        // Strict gate: never persist or navigate when server or IMEI check fails.
        _lastProbeSuccess = false;
        _statusMessage = result.message;
        return;
      }

      await _localStorageService.saveServerConfig(
        ip: cleanIp,
        port: cleanPort,
        baseUrl: baseUrl,
      );
      await _localStorageService.saveCompanyProfile(
        name: result.companyName ?? '',
        city: result.companyCity ?? '',
      );
      _companyAuthService.setBaseUrl(baseUrl);

      if (context.mounted) {
        final appState = context.read<AppStateProvider>();
        appState.setServerConfig(
          ip: cleanIp,
          port: cleanPort,
          baseUrl: baseUrl,
          imei: _imei,
          companyName: result.companyName ?? '',
          companyCity: result.companyCity ?? '',
          initData: result.initData,
        );
        appState.setGatewayConnected(true);
      }

      _lastProbeSuccess = true;
      _statusMessage = result.message;

      if (canGoBack) {
        _navigationService.back(result: true);
      } else {
        await _navigationService.pushNamedAndRemoveUntil(Routes.homeView);
      }
    } finally {
      _isAuthenticating = false;
      notifyListeners();
    }
  }

  void onBackPressed() {
    if (canGoBack) {
      _navigationService.back(result: false);
    }
  }

  void dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void onDispose() {
    serverIpController.removeListener(_onInputChanged);
    serverPortController.removeListener(_onInputChanged);
    serverIpController.dispose();
    serverPortController.dispose();
    serverIpFocus.dispose();
    serverPortFocus.dispose();
  }
}
