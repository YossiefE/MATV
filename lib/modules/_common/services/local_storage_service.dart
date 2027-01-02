import 'package:matv_app/core/config/app.config.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent local storage service backed by [SharedPreferences].
/// Mirrors `/lib/services/local_storage_service.dart` for server URL,
/// IP, port, and device IMEI persistence across app restarts.
class LocalStorageService {
  SharedPreferences? _prefs;
  String _selectedLanguage = 'EN';

  /// Must be called during app startup (in `setupLocator`).
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final savedLang = _prefs?.getString(AppConfig.kspSelectedLanguage);
    if (savedLang != null && savedLang.isNotEmpty) {
      _selectedLanguage = savedLang;
    }
  }

  /// For tests or delayed initialization.
  bool get isInitialized => _prefs != null;

  String get selectedLanguage =>
      _prefs?.getString(AppConfig.kspSelectedLanguage) ?? _selectedLanguage;

  set selectedLanguage(String lang) {
    _selectedLanguage = lang;
    _prefs?.setString(AppConfig.kspSelectedLanguage, lang);
  }

  String? get savedThemeMode => _prefs?.getString(AppConfig.kspThemeMode);

  Future<void> setThemeMode(String mode) async {
    await _prefs?.setString(AppConfig.kspThemeMode, mode);
  }

  // ---------------------------------------------------------------------------
  // Server Parameters (IP, Port, Base URL)
  // ---------------------------------------------------------------------------

  String? get serverIp => _prefs?.getString(AppConfig.kspServerIp);

  String? get serverPort => _prefs?.getString(AppConfig.kspServerPort);

  String? get baseUrl => _prefs?.getString(AppConfig.kspServerBaseUrl);

  /// Returns `true` only when a valid server IP, port, and normalized base URL
  /// are all stored locally.
  bool get hasServerConfig {
    final ip = serverIp?.trim() ?? '';
    final port = serverPort?.trim() ?? '';
    final url = baseUrl?.trim() ?? '';
    return ip.isNotEmpty && port.isNotEmpty && isValidServerUrl(url);
  }

  /// Persists validated server parameters to local storage.
  Future<void> saveServerConfig({
    required String ip,
    required String port,
    required String baseUrl,
  }) async {
    final normalizedIp = stripSchemeAndPath(ip);
    final normalizedPort = port.trim();
    final normalizedUrl = normalizeServerUrl(baseUrl);

    await _prefs?.setString(AppConfig.kspServerIp, normalizedIp);
    await _prefs?.setString(AppConfig.kspServerPort, normalizedPort);
    await _prefs?.setString(AppConfig.kspServerBaseUrl, normalizedUrl);
  }

  /// Clears stored server IP, port, base URL, and company profile (invoked on logout).
  Future<void> clearServerConfig() async {
    await _prefs?.remove(AppConfig.kspServerIp);
    await _prefs?.remove(AppConfig.kspServerPort);
    await _prefs?.remove(AppConfig.kspServerBaseUrl);
    await _prefs?.remove(AppConfig.kspCompanyName);
    await _prefs?.remove(AppConfig.kspCompanyCity);
  }

  // ---------------------------------------------------------------------------
  // Authenticated Company Profile (Name & City)
  // ---------------------------------------------------------------------------

  String? get companyName => _prefs?.getString(AppConfig.kspCompanyName);

  String? get companyCity => _prefs?.getString(AppConfig.kspCompanyCity);

  Future<void> saveCompanyProfile({
    required String name,
    required String city,
  }) async {
    await _prefs?.setString(AppConfig.kspCompanyName, name.trim());
    await _prefs?.setString(AppConfig.kspCompanyCity, city.trim());
  }

  // ---------------------------------------------------------------------------
  // Device IMEI / ID
  // ---------------------------------------------------------------------------

  String? get deviceImei => _prefs?.getString(AppConfig.kspDeviceImei);

  Future<void> setDeviceImei(String imei) async {
    await _prefs?.setString(AppConfig.kspDeviceImei, imei.trim());
  }

  // ---------------------------------------------------------------------------
  // URL Helpers (shared with ViewModels & Services)
  // ---------------------------------------------------------------------------

  static String normalizeServerUrl(String raw) {
    var value = raw.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  static String stripSchemeAndPath(String raw) {
    var value = normalizeServerUrl(raw);
    if (value.startsWith('https://')) {
      value = value.substring('https://'.length);
    } else if (value.startsWith('http://')) {
      value = value.substring('http://'.length);
    }
    final slashIndex = value.indexOf('/');
    if (slashIndex >= 0) {
      value = value.substring(0, slashIndex);
    }
    final colonIndex = value.indexOf(':');
    if (colonIndex >= 0) {
      value = value.substring(0, colonIndex);
    }
    return value.trim();
  }

  static String? buildBaseUrl({
    required String rawHost,
    required String rawPort,
  }) {
    final trimmedRaw = rawHost.trim();
    final scheme = trimmedRaw.startsWith('https://') ? 'https://' : 'http://';
    final host = stripSchemeAndPath(trimmedRaw);
    if (host.isEmpty) return null;

    final portStr = rawPort.trim();
    if (portStr.isEmpty) return null;
    final port = int.tryParse(portStr);
    if (port == null || port < 1 || port > 65535) return null;

    final candidate = '$scheme$host:$port';
    return isValidServerUrl(candidate) ? candidate : null;
  }

  static bool isValidServerUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return false;
    final uri = Uri.tryParse(raw.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
