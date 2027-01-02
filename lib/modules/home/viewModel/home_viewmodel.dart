import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:matv_app/app/app.dialogs.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/app/app.router.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
import 'package:matv_app/core/config/app.config.dart';
import 'package:matv_app/core/entities/announcement_item.dart';
import 'package:matv_app/core/entities/guest_info.dart';
import 'package:matv_app/core/entities/room_info.dart';
import 'package:matv_app/core/entities/tv_menu_tile.dart';
import 'package:matv_app/modules/_common/extensions/string_tr_ext.dart';
import 'package:matv_app/modules/_common/services/company_auth_service.dart';
import 'package:matv_app/modules/_common/services/guest_tv_service.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';
import 'package:provider/provider.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

/// HomeViewModel following `cndroidPOS/lib/modules/home/viewModel/home_viewmodel.dart`.
/// Manages D-pad remote focus, live clock display, static launcher tiles,
/// theme toggle (light default / dark), Amharic localization, and dialogs.
class HomeViewModel extends BaseViewModel {
  final BuildContext context;

  HomeViewModel({required this.context});

  final _guestTvService = locator<GuestTvService>();
  final _dialogService = locator<DialogService>();
  final _localStorageService = locator<LocalStorageService>();
  final _companyAuthService = locator<CompanyAuthService>();
  final _navigationService = locator<NavigationService>();

  final FocusNode keyboardFocusNode = FocusNode();

  List<TvMenuTile> _tiles = [];
  List<AnnouncementItem> _announcements = [];
  int _focusedIndex = 0;
  String _clockLabel = AppConfig.defaultTimeLabel;
  Timer? _clockTimer;
  bool _useStaticScreenshotClock = true;

  List<TvMenuTile> get tiles => _tiles;
  List<AnnouncementItem> get announcements => _announcements;
  int get focusedIndex => _focusedIndex;
  String get clockLabel => _clockLabel;

  TvMenuTile? get focusedTile =>
      _tiles.isEmpty ? null : _tiles[_focusedIndex.clamp(0, _tiles.length - 1)];

  AnnouncementItem? get currentAnnouncement =>
      _announcements.isEmpty ? null : _announcements.first;

  GuestInfo get guest => context.read<AppStateProvider>().guest;
  RoomInfo get room => context.read<AppStateProvider>().room;

  void setUp() {
    _reloadLocalizedData();
    _focusedIndex = 0;

    _clockLabel = AppConfig.defaultTimeLabel;
    _useStaticScreenshotClock = true;

    keyboardFocusNode.requestFocus();
    notifyListeners();
  }

  void _reloadLocalizedData() {
    _tiles = _guestTvService.fetchMenuTiles();
    _announcements = _guestTvService.fetchAnnouncements();
  }

  /// Toggles between the Slide 11 reference time (19:42) and the live device clock.
  void toggleClockMode() {
    _useStaticScreenshotClock = !_useStaticScreenshotClock;
    if (_useStaticScreenshotClock) {
      _clockTimer?.cancel();
      _clockTimer = null;
      _clockLabel = AppConfig.defaultTimeLabel;
    } else {
      _updateLiveClock();
      _clockTimer?.cancel();
      _clockTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => _updateLiveClock(),
      );
    }
    notifyListeners();
  }

  void _updateLiveClock() {
    _clockLabel = DateFormat('HH:mm').format(DateTime.now());
    notifyListeners();
  }

  void setFocusedIndex(int index) {
    if (_tiles.isEmpty) return;
    final clamped = index.clamp(0, _tiles.length - 1);
    if (clamped == _focusedIndex) return;
    _focusedIndex = clamped;
    notifyListeners();
  }

  void moveFocusLeft() {
    if (_tiles.isEmpty) return;
    _focusedIndex = (_focusedIndex - 1 + _tiles.length) % _tiles.length;
    notifyListeners();
  }

  void moveFocusRight() {
    if (_tiles.isEmpty) return;
    _focusedIndex = (_focusedIndex + 1) % _tiles.length;
    notifyListeners();
  }

  /// Handles TV remote D-pad / keyboard arrows and OK/Enter key presses.
  KeyEventResult handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      moveFocusRight();
      return KeyEventResult.handled;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      moveFocusLeft();
      return KeyEventResult.handled;
    } else if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.select ||
        event.logicalKey == LogicalKeyboardKey.gameButtonA ||
        event.logicalKey == LogicalKeyboardKey.space) {
      final tile = focusedTile;
      if (tile != null) {
        onTilePressed(tile, _focusedIndex);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> onTilePressed(TvMenuTile tile, int index) async {
    setFocusedIndex(index);
    await _dialogService.showCustomDialog(
      variant: DialogType.tvFeature,
      title: tile.title,
      data: tile,
      barrierDismissible: true,
    );
    keyboardFocusNode.requestFocus();
  }

  Future<void> onCycleLanguage() async {
    await context.read<AppStateProvider>().cycleLanguage();
    _reloadLocalizedData();
    notifyListeners();
  }

  void onToggleTheme() {
    context.read<AppStateProvider>().toggleTheme();
    notifyListeners();
  }

  /// Clears stored company server IP/port/baseUrl and redirects back to
  /// [Routes.serverConfigView] for re-authentication.
  Future<void> onLogout() async {
    final res = await _dialogService.showConfirmationDialog(
      title: 'logout_confirm_title'.tr(),
      description: 'logout_confirm_body'.tr(),
      confirmationTitle: 'logout_label'.tr(),
      cancelTitle: 'logout_cancel'.tr(),
      barrierDismissible: true,
    );

    if (res?.confirmed != true) {
      keyboardFocusNode.requestFocus();
      return;
    }

    await _localStorageService.clearServerConfig();
    _companyAuthService.clearBaseUrl();

    if (context.mounted) {
      context.read<AppStateProvider>().clearServerConfig();
    }

    await _navigationService.pushNamedAndRemoveUntil(Routes.serverConfigView);
  }

  void onDispose() {
    _clockTimer?.cancel();
    keyboardFocusNode.dispose();
  }
}
