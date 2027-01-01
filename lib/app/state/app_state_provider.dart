import 'package:flutter/material.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/core/entities/guest_info.dart';
import 'package:matv_app/core/entities/room_info.dart';
import 'package:matv_app/modules/_common/services/guest_tv_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:matv_app/modules/_common/services/localization_service_service.dart';

/// App-level state provider following `cndroidPOS/lib/app/state/app_state_provider.dart`.
/// Defaults to **ThemeMode.light** and manages live English / Amharic locale switching.
class AppStateProvider with ChangeNotifier {
  final _guestTvService = locator<GuestTvService>();
  final _localStorageService = locator<LocalStorageService>();
  final _localizationService = locator<LocalizationService>();

  late GuestInfo _guest;
  late RoomInfo _room;
  bool _isGatewayConnected = true;

  /// Default theme is Light (user requirement).
  ThemeMode _themeMode = ThemeMode.light;

  AppStateProvider() {
    _guest = _guestTvService.fetchCurrentGuest();
    _room = _guestTvService.fetchRoomInfo();
  }

  GuestInfo get guest => _guest;
  RoomInfo get room => _room;
  bool get isGatewayConnected => _isGatewayConnected;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  Locale get currentLocale => _localizationService.currentLocale;
  String get selectedLanguage => _localizationService.currentLangShort;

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
