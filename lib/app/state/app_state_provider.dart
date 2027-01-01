import 'package:flutter/material.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/core/entities/guest_info.dart';
import 'package:matv_app/core/entities/room_info.dart';
import 'package:matv_app/modules/_common/services/guest_tv_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';

/// App-level state provider following `cndroidPOS/lib/app/state/app_state_provider.dart`.
/// Holds guest session, room mapping, gateway status, and selected language.
class AppStateProvider with ChangeNotifier {
  final _guestTvService = locator<GuestTvService>();
  final _localStorageService = locator<LocalStorageService>();

  late GuestInfo _guest;
  late RoomInfo _room;
  bool _isGatewayConnected = true;

  AppStateProvider() {
    _guest = _guestTvService.fetchCurrentGuest();
    _room = _guestTvService.fetchRoomInfo();
  }

  GuestInfo get guest => _guest;
  RoomInfo get room => _room;
  bool get isGatewayConnected => _isGatewayConnected;
  String get selectedLanguage => _localStorageService.selectedLanguage;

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

  void cycleLanguage() {
    const languages = ['EN', 'አማ'];
    final currentIndex = languages.indexOf(_localStorageService.selectedLanguage);
    final nextIndex = (currentIndex + 1) % languages.length;
    _localStorageService.selectedLanguage = languages[nextIndex];
    notifyListeners();
  }
}
