import 'package:flutter/material.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/core/config/app.config.dart';
import 'package:matv_app/core/entities/guest_info.dart';
import 'package:matv_app/core/entities/room_info.dart';
import 'package:matv_app/modules/_common/services/guest_tv_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:matv_app/modules/_common/services/localization_service_service.dart';

/// App-level state provider following `lib/app/state/app_state_provider.dart`.
/// Defaults to **ThemeMode.light** and manages live English / Amharic locale switching.
class AppStateProvider with ChangeNotifier {
  final _guestTvService = locator<GuestTvService>();
  final _localStorageService = locator<LocalStorageService>();
  final _localizationService = locator<LocalizationService>();

  late GuestInfo _guest;
  late RoomInfo _room;
  bool _isGatewayConnected = true;

  // Company server auth state (hydrated from LocalStorageService on startup,
  // cleared on logout).
  String? _serverIp;
  String? _serverPort;
  String? _serverBaseUrl;
  String _deviceImei = '';
  String _companyName = '';
  String _companyCity = '';
  Map<String, dynamic>? _companyInitData;

  /// Default theme is Light (user requirement).
  ThemeMode _themeMode = ThemeMode.light;

  AppStateProvider() {
    _guest = _guestTvService.fetchCurrentGuest();
    _room = _guestTvService.fetchRoomInfo();
    _hydrateFromStorage();
  }

  void _hydrateFromStorage() {
    if (_localStorageService.hasServerConfig) {
      _serverIp = _localStorageService.serverIp;
      _serverPort = _localStorageService.serverPort;
      _serverBaseUrl = _localStorageService.baseUrl;
    }
    _companyName = _localStorageService.companyName ?? '';
    _companyCity = _localStorageService.companyCity ?? '';
    _deviceImei = _localStorageService.deviceImei ?? '';
  }

  GuestInfo get guest => _guest;
  RoomInfo get room => _room;
  bool get isGatewayConnected => _isGatewayConnected;

  String? get serverIp => _serverIp;
  String? get serverPort => _serverPort;
  String? get serverBaseUrl => _serverBaseUrl;
  String get deviceImei => _deviceImei;
  String get companyName => _companyName;
  String get companyCity => _companyCity;
  Map<String, dynamic>? get companyInitData => _companyInitData;
  bool get isServerConfigured =>
      (_serverIp?.isNotEmpty ?? false) &&
      (_serverPort?.isNotEmpty ?? false) &&
      (_serverBaseUrl?.isNotEmpty ?? false);

  /// Dynamic header title built from authenticated company name & city.
  /// - Uses exact city when returned by API.
  /// - Uses "HARAR" if the hotel is Ras Hotel and no city was returned.
  /// - Otherwise omits city cleanly.
  String get resolvedCompanyName =>
      _companyName.trim().isNotEmpty ? _companyName.trim() : '';

  String get resolvedCompanyCity {
    final trimmedCity = _companyCity.trim();
    if (trimmedCity.isNotEmpty) return trimmedCity;
    if (_companyName.toLowerCase().contains('ras')) {
      return AppConfig.hotelCity;
    }
    return '';
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  Locale get currentLocale => _localizationService.currentLocale;
  String get selectedLanguage => _localizationService.currentLangShort;

  void setServerConfig({
    required String ip,
    required String port,
    required String baseUrl,
    String? imei,
    String? companyName,
    String? companyCity,
    Map<String, dynamic>? initData,
  }) {
    _serverIp = ip;
    _serverPort = port;
    _serverBaseUrl = baseUrl;
    if (imei != null && imei.isNotEmpty) {
      _deviceImei = imei;
    }
    if (companyName != null) {
      _companyName = companyName.trim();
    }
    if (companyCity != null) {
      _companyCity = companyCity.trim();
    }
    if (initData != null) {
      _companyInitData = initData;
    }
    notifyListeners();
  }

  void setCompanyProfile({
    required String name,
    required String city,
  }) {
    final trimmedName = name.trim();
    final trimmedCity = city.trim();
    if (_companyName == trimmedName && _companyCity == trimmedCity) return;
    _companyName = trimmedName;
    _companyCity = trimmedCity;
    notifyListeners();
  }

  void setDeviceImei(String imei) {
    if (_deviceImei == imei) return;
    _deviceImei = imei;
    notifyListeners();
  }

  void clearServerConfig() {
    _serverIp = null;
    _serverPort = null;
    _serverBaseUrl = null;
    _companyName = '';
    _companyCity = '';
    _companyInitData = null;
    _isGatewayConnected = false;
    notifyListeners();
  }

  void updateGuest(GuestInfo guest) {
    _guest = guest;
    notifyListeners();
  }

  void updateRoom(RoomInfo room) {
    _room = room;
    notifyListeners();
  }

  void setGatewayConnected(bool connected) {
    if (_isGatewayConnected == connected) return;
    _isGatewayConnected = connected;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  Future<void> cycleLanguage() async {
    final nextCode =
        _localizationService.currentLocale.languageCode == 'en' ? 'am' : 'en';
    await setLocale(Locale(nextCode));
  }

  Future<void> setLocale(Locale locale) async {
    await _localizationService.load(locale);
    _localStorageService.selectedLanguage =
        _localizationService.currentLangShort;
    notifyListeners();
  }
}
