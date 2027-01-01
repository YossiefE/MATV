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
}
