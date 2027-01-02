// ignore_for_file: constant_identifier_names

/// Company API constants & headers mirroring `kds_v2/lib/app/api/constants/api.constant.dart`.
class ApiConstants {
  ApiConstants._();

  static const Map<String, String> MAIN_API_AUTH_HEADER = {
    'x-api-key': '4ABD3B1B-27CD-4B7E-BD45-F3258AF55AA2',
  };

  /// Primary health & connectivity endpoint used by Red Cloud Main API.
  static const String serverTimeEndpoint = 'api/CommonLibrary/server-time';

  /// KDS/Device init endpoint used for company/device verification.
  static const String initKdsEndpoint = 'api/KDS/initKds';

  /// Device lookup endpoint (checks if IMEI exists in company database).
  static const String deviceDynamicEndpoint = 'api/Device/dynamic';

  /// Default device preference ID matching `kds_v2` `AppConfig.PREFERENCE`.
  static const int devicePreference = 561;

  /// Company / branch metadata endpoints.
  static const String consigneeUnitDynamicEndpoint = 'api/ConsigneeUnit/dynamic';
  static const String consigneeDynamicEndpoint = 'api/Consignee/dynamic';

  /// Fallback offline health endpoint.
  static const String healthEndpoint = 'health';

  /// Platform method channel for retrieving native device IMEI / Android ID.
  static const String deviceChannel = 'com.redcloud.matv_app/channel';
  static const String getDeviceImeiMethod = 'getDeviceIMEI';
}
