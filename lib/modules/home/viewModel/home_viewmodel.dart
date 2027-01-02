import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:matv_app/app/app.dialogs.dart';
import 'package:matv_app/app/app.locator.dart';
import 'package:matv_app/app/app.router.dart';
import 'package:matv_app/app/state/app_state_provider.dart';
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

/// HomeViewModel managing:
/// - Exact live device clock (always current time, no static toggle)
/// - Dynamic company name & city hydration from authenticated backend
/// - Complete circular TV navigation ring:
///   0..5: Menu tiles (Live TV -> Hotel guide -> Restaurant -> Room service -> My bill -> Messages)
///   6:    Theme toggle (Light / Dark)
///   7:    Language toggle (EN / አማ)
///   Right from 7 wraps to 0 (Live TV); Left from 0 wraps to 7 (Language).
class HomeViewModel extends BaseViewModel {
  final BuildContext context;

  HomeViewModel({required this.context});

  static const int themeFocusOffset = 0; // relative to _tiles.length
  static const int languageFocusOffset = 1; // relative to _tiles.length

  final _guestTvService = locator<GuestTvService>();
  final _dialogService = locator<DialogService>();
  final _localStorageService = locator<LocalStorageService>();
  final _companyAuthService = locator<CompanyAuthService>();
  final _navigationService = locator<NavigationService>();

  final FocusNode keyboardFocusNode = FocusNode();

  List<TvMenuTile> _tiles = [];
  List<AnnouncementItem> _announcements = [];
  int _focusedIndex = 0;
  String _clockLabel = '';
  Timer? _clockTimer;

  List<TvMenuTile> get tiles => _tiles;
  List<AnnouncementItem> get announcements => _announcements;
  int get focusedIndex => _focusedIndex;
  String get clockLabel => _clockLabel;

  int get _themeIndex => _tiles.length + themeFocusOffset;
  int get _languageIndex => _tiles.length + languageFocusOffset;
  int get totalNavItems => _tiles.length + 2; // tiles + theme + language

  bool get isThemeFocused => _focusedIndex == _themeIndex;
  bool get isLanguageFocused => _focusedIndex == _languageIndex;

  TvMenuTile? get focusedTile =>
      (_focusedIndex >= 0 && _focusedIndex < _tiles.length)
          ? _tiles[_focusedIndex]
          : null;

  /// Contextual label shown next to the bottom `OK` button.
  String get focusedActionLabel {
    if (isThemeFocused) {
      final isDark = context.read<AppStateProvider>().isDark;
      return isDark ? 'theme_light'.tr() : 'theme_dark'.tr();
    }
    if (isLanguageFocused) {
      final lang = context.read<AppStateProvider>().selectedLanguage;
      return lang == 'EN' ? 'አማርኛ' : 'English';
    }
    return focusedTile?.title ?? 'tile_live_tv'.tr();
  }

  /// Dynamic ambient glow accent for the currently focused element.
  Color get focusedAccentColor {
    if (focusedTile != null) return focusedTile!.baseColor;
    if (isThemeFocused) return const Color(0xFFF5A623);
    return const Color(0xFF008E86);
  }

  AnnouncementItem? get currentAnnouncement =>
      _announcements.isEmpty ? null : _announcements.first;

  GuestInfo get guest => context.read<AppStateProvider>().guest;
  RoomInfo get room => context.read<AppStateProvider>().room;

  void setUp() {
    _reloadLocalizedData();
    _focusedIndex = 0; // Starts focused on Live TV

    // Always render exact live clock time (no static screenshot toggle).
    _updateLiveClock();
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _updateLiveClock(),
    );

    _ensureCompanyProfileLoaded();

    keyboardFocusNode.requestFocus();
    notifyListeners();
  }

  void _reloadLocalizedData() {
    _tiles = _guestTvService.fetchMenuTiles();
    _announcements = _guestTvService.fetchAnnouncements();
  }

  void _updateLiveClock() {
    final now = DateFormat('HH:mm').format(DateTime.now());
    if (_clockLabel == now) return;
    _clockLabel = now;
    notifyListeners();
  }

  /// Backfills company name & city for devices authenticated before this update.
  Future<void> _ensureCompanyProfileLoaded() async {
    final appState = context.read<AppStateProvider>();
    final baseUrl = appState.serverBaseUrl ?? _localStorageService.baseUrl;
    if (appState.resolvedCompanyName.isNotEmpty ||
        baseUrl == null ||
        baseUrl.isEmpty) {
      return;
    }

    final deviceMap = appState.companyInitData?['device'];
    final profile = await _companyAuthService.fetchCompanyProfile(
      baseUrl: baseUrl,
      deviceRecord:
          deviceMap is Map ? Map<String, dynamic>.from(deviceMap) : null,
    );

    if (profile.name.isEmpty && profile.city.isEmpty) return;

    await _localStorageService.saveCompanyProfile(
      name: profile.name,
      city: profile.city,
    );

    if (context.mounted) {
      context.read<AppStateProvider>().setCompanyProfile(
            name: profile.name,
            city: profile.city,
          );
    }
  }

  void setFocusedIndex(int index) {
    if (totalNavItems <= 0) return;
    final clamped = index.clamp(0, totalNavItems - 1);
    if (clamped == _focusedIndex) return;
    _focusedIndex = clamped;
    notifyListeners();
  }

  void focusThemeToggle() => setFocusedIndex(_themeIndex);
  void focusLanguageToggle() => setFocusedIndex(_languageIndex);

  /// Moves left in the full circular ring:
  /// Live TV (0) -> Language (7) -> Theme (6) -> Messages (5) -> ... -> Hotel guide (1) -> Live TV (0)
  void moveFocusLeft() {
    if (totalNavItems <= 0) return;
    _focusedIndex = (_focusedIndex - 1 + totalNavItems) % totalNavItems;
    keyboardFocusNode.requestFocus();
    notifyListeners();
  }

  /// Moves right in the full circular ring:
  /// Live TV (0) -> Hotel guide (1) -> ... -> Messages (5) -> Theme (6) -> Language (7) -> Live TV (0)
  void moveFocusRight() {
    if (totalNavItems <= 0) return;
    _focusedIndex = (_focusedIndex + 1) % totalNavItems;
    keyboardFocusNode.requestFocus();
    notifyListeners();
  }

  /// Activates the currently focused/hovered item (tile, theme toggle, or language toggle).
  Future<void> activateFocused() async {
    if (isThemeFocused) {
      onToggleTheme();
      return;
    }
    if (isLanguageFocused) {
      await onCycleLanguage();
      return;
    }
    final tile = focusedTile;
    if (tile != null) {
      await onTilePressed(tile, _focusedIndex);
    }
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
      activateFocused();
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
    keyboardFocusNode.requestFocus();
    notifyListeners();
  }

  void onToggleTheme() {
    context.read<AppStateProvider>().toggleTheme();
    keyboardFocusNode.requestFocus();
    notifyListeners();
  }

  /// Clears stored company server IP/port/baseUrl/profile and redirects back to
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
