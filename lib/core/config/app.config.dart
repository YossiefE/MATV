/// Central application configuration for Ras Hotel Guest TV System.
/// Mirrors `cndroidPOS/lib/core/config/app.config.dart` pattern.
class AppConfig {
  AppConfig._();

  static const String appName = 'Ras Hotel Guest TV';
  static const String hotelName = 'RAS HOTEL';
  static const String hotelCity = 'HARAR';
  static const String hotelBrandHeader = '$hotelName  ·  $hotelCity';
  static const String defaultRoomNumber = '101';
  static const String defaultGuestName = 'Ms. Hana';
  static const String defaultWelcomeMessage =
      'We hope you enjoy your stay in Harar.';
  static const String defaultAnnouncement =
      'Hotel announcements and front-desk messages appear here';
  static const String defaultTimeLabel = '19:42';
  static const String providerBrand = 'Red Cloud ICT Solutions';
  static String langLocale = 'en';

  /// Debug fallback IMEI matching `/lib/app/config/AppConfig.dart`.
  static const String testDeviceImei = 'e8e4de1ac096876c';

  /// SharedPreferences keys mirroring `kds_v2`.
  static const String kspServerBaseUrl = 'spServerBaseUrl';
  static const String kspServerIp = 'spServerIp';
  static const String kspServerPort = 'spServerPort';
  static const String kspDeviceImei = 'spDeviceImei';
  static const String kspSelectedLanguage = 'spSelectedLanguage';
  static const String kspThemeMode = 'spThemeMode';
  static const String kspCompanyName = 'spCompanyName';
  static const String kspCompanyCity = 'spCompanyCity';
}
