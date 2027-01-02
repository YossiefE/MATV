import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:matv_app/core/config/api.constants.dart';
import 'package:matv_app/modules/_common/services/local_storage_service.dart';

/// Structured outcome of a server parameter authentication / verification probe.
class ServerAuthResult {
  final bool success;
  final bool isUnauthorized;
  final bool deviceNotFound;
  final int? statusCode;
  final String message;
  final String? baseUrl;
  final String? companyName;
  final String? companyCity;
  final Map<String, dynamic>? initData;

  const ServerAuthResult({
    required this.success,
    required this.message,
    this.isUnauthorized = false,
    this.deviceNotFound = false,
    this.statusCode,
    this.baseUrl,
    this.companyName,
    this.companyCity,
    this.initData,
  });
}

/// Simple resolved company header profile.
class CompanyProfile {
  final String name;
  final String city;

  const CompanyProfile({
    required this.name,
    required this.city,
  });
}

/// Company API authentication & server verification service.
/// Ports the exact auth header, probe sequence, and device IMEI DB check from `kds_v2`:
/// 1. `GET {baseUrl}/api/CommonLibrary/server-time` with `x-api-key`
/// 2. `GET {baseUrl}` root endpoint check (fallback)
/// 3. `GET {baseUrl}/api/Device/dynamic?DeviceValue={imei}&Preference=561`
///    (verifies the device IMEI exists in the company database before saving)
class CompanyAuthService {
  String _baseUrl = '';

  String get baseUrl => _baseUrl;

  bool get hasBaseUrl => LocalStorageService.isValidServerUrl(_baseUrl);

  void setBaseUrl(String url) {
    _baseUrl = LocalStorageService.normalizeServerUrl(url);
  }

  void clearBaseUrl() {
    _baseUrl = '';
  }

  Map<String, String> get _authHeaders => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        ...ApiConstants.MAIN_API_AUTH_HEADER,
      };

  /// Verifies reachability and API key authentication for [baseUrl].
  /// When [requireDeviceRegistered] is `true` (used when saving / pressing Start),
  /// it also checks the database via `api/Device/dynamic` and fails with
  /// [ServerAuthResult.deviceNotFound] if the [imei] is not registered.
  Future<ServerAuthResult> authenticateServer({
    required String baseUrl,
    required String imei,
    String? displayLabel,
    bool requireDeviceRegistered = true,
    Duration timeout = const Duration(seconds: 7),
  }) async {
    final normalizedUrl = LocalStorageService.normalizeServerUrl(baseUrl);
    final label = displayLabel ?? normalizedUrl;

    if (!LocalStorageService.isValidServerUrl(normalizedUrl)) {
      return const ServerAuthResult(
        success: false,
        message: 'Invalid server URL or port format.',
      );
    }

    bool serverReachable = false;
    String connectedMessage = 'Connected to Red Cloud API at $label';

    // 1. Primary check: Red Cloud Main API server-time endpoint
    try {
      final res = await http
          .get(
            Uri.parse('$normalizedUrl/${ApiConstants.serverTimeEndpoint}'),
            headers: _authHeaders,
          )
          .timeout(timeout);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        serverReachable = true;
      } else if (res.statusCode == 401 || res.statusCode == 403) {
        return ServerAuthResult(
          success: false,
          isUnauthorized: true,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          message: 'Authentication failed (HTTP ${res.statusCode}) at $label.',
        );
      } else {
        debugPrint(
          '[CompanyAuth] server-time returned HTTP ${res.statusCode} for $label',
        );
      }
    } on TimeoutException {
      debugPrint('[CompanyAuth] server-time timed out for $label');
    } catch (e) {
      debugPrint('[CompanyAuth] server-time probe failed: $e');
    }

    // 2. Fallback: root API endpoint (matches kds_v2 QueueServerConfigViewModel)
    if (!serverReachable) {
      try {
        final res = await http
            .get(Uri.parse(normalizedUrl), headers: _authHeaders)
            .timeout(timeout);

        if (res.statusCode >= 200 && res.statusCode < 300) {
          serverReachable = true;
          connectedMessage = 'Connected to server at $label';
          try {
            final body = jsonDecode(res.body);
            if (body is Map && body['message'] != null) {
              connectedMessage = body['message'].toString();
            }
          } catch (_) {
            // Non-JSON 2xx still indicates a live server.
          }
        } else if (res.statusCode == 401 || res.statusCode == 403) {
          return ServerAuthResult(
            success: false,
            isUnauthorized: true,
            statusCode: res.statusCode,
            baseUrl: normalizedUrl,
            message:
                'Authentication failed (HTTP ${res.statusCode}) at $label.',
          );
        } else {
          return ServerAuthResult(
            success: false,
            statusCode: res.statusCode,
            baseUrl: normalizedUrl,
            message: 'Server returned HTTP ${res.statusCode} at $label.',
          );
        }
      } on TimeoutException {
        debugPrint('[CompanyAuth] root probe timed out for $label');
      } catch (e) {
        debugPrint('[CompanyAuth] root probe failed: $e');
      }
    }

    // 3. Fallback: /health endpoint (matches kds_v2 offline server probe)
    if (!serverReachable) {
      try {
        final res = await http
            .get(
              Uri.parse('$normalizedUrl/${ApiConstants.healthEndpoint}'),
              headers: _authHeaders,
            )
            .timeout(const Duration(seconds: 5));

        if (res.statusCode >= 200 && res.statusCode < 300) {
          serverReachable = true;
          connectedMessage = 'Connected to local server at $label';
        }
      } catch (e) {
        debugPrint('[CompanyAuth] health probe failed: $e');
      }
    }

    if (!serverReachable) {
      return ServerAuthResult(
        success: false,
        baseUrl: normalizedUrl,
        message:
            'Could not reach $label. Verify the IP, port, and network connection.',
      );
    }

    // 4. Verify device IMEI exists in database (exact kds_v2 Device/dynamic check)
    if (!requireDeviceRegistered) {
      return ServerAuthResult(
        success: true,
        statusCode: 200,
        baseUrl: normalizedUrl,
        message: connectedMessage,
      );
    }

    return verifyDeviceImeiExists(
      baseUrl: normalizedUrl,
      imei: imei,
      timeout: timeout,
    );
  }

  /// Checks whether [imei] exists in the database via:
  /// `GET {baseUrl}/api/Device/dynamic?DeviceValue={imei}&Preference=561`
  Future<ServerAuthResult> verifyDeviceImeiExists({
    required String baseUrl,
    required String imei,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final normalizedUrl = LocalStorageService.normalizeServerUrl(baseUrl);
    final trimmedImei = imei.trim();

    if (trimmedImei.isEmpty) {
      return ServerAuthResult(
        success: false,
        deviceNotFound: true,
        baseUrl: normalizedUrl,
        message: 'Device is not found. Missing device IMEI.',
      );
    }

    try {
      final uri = Uri.parse(
        '$normalizedUrl/${ApiConstants.deviceDynamicEndpoint}'
        '?DeviceValue=${Uri.encodeQueryComponent(trimmedImei)}'
        '&Preference=${ApiConstants.devicePreference}',
      );
      final res = await http.get(uri, headers: _authHeaders).timeout(timeout);

      if (res.statusCode == 401 || res.statusCode == 403) {
        return ServerAuthResult(
          success: false,
          isUnauthorized: true,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          message:
              'Authentication failed (HTTP ${res.statusCode}) while checking device.',
        );
      }

      if (res.statusCode < 200 || res.statusCode >= 300) {
        return ServerAuthResult(
          success: false,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          message:
              'Failed to verify device (HTTP ${res.statusCode}). Please try again.',
        );
      }

      final dynamic decoded = jsonDecode(res.body);
      final List<dynamic> deviceList = decoded is List
          ? decoded
          : (decoded is Map && decoded['data'] is List
              ? decoded['data'] as List<dynamic>
              : const []);

      if (deviceList.isEmpty) {
        return ServerAuthResult(
          success: false,
          deviceNotFound: true,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          message:
              'Device is not found. Please register IMEI ($trimmedImei) first.',
        );
      }

      final firstDevice = deviceList.first is Map
          ? Map<String, dynamic>.from(deviceList.first as Map)
          : <String, dynamic>{};

      // Fetch company name & city from backend records.
      final companyProfile = await fetchCompanyProfile(
        baseUrl: normalizedUrl,
        deviceRecord: firstDevice,
        timeout: timeout,
      );

      // Best-effort fetch of optional KDS init data without blocking login.
      final initData = await _tryInitDevice(
        normalizedUrl: normalizedUrl,
        imei: trimmedImei,
        timeout: timeout,
      );

      return ServerAuthResult(
        success: true,
        statusCode: res.statusCode,
        baseUrl: normalizedUrl,
        companyName: companyProfile.name,
        companyCity: companyProfile.city,
        initData: {
          'device': firstDevice,
          if (initData != null) 'init': initData,
        },
        message: 'Device verified successfully.',
      );
    } on TimeoutException {
      return ServerAuthResult(
        success: false,
        baseUrl: normalizedUrl,
        message: 'Timed out while verifying device IMEI on server.',
      );
    } catch (e) {
      debugPrint('[CompanyAuth] verifyDeviceImeiExists error: $e');
      return ServerAuthResult(
        success: false,
        baseUrl: normalizedUrl,
        message: 'Could not verify device IMEI. Please try again.',
      );
    }
  }

  /// Calls `api/KDS/initKds?imei={imei}&oldOrderIds=-1` to optionally fetch
  /// company/device metadata when the backend exposes it.
  Future<Map<String, dynamic>?> _tryInitDevice({
    required String normalizedUrl,
    required String imei,
    required Duration timeout,
  }) async {
    if (imei.trim().isEmpty) return null;
    try {
      final uri = Uri.parse(
        '$normalizedUrl/${ApiConstants.initKdsEndpoint}?imei=${Uri.encodeQueryComponent(imei.trim())}&oldOrderIds=-1',
      );
      final res = await http.get(uri, headers: _authHeaders).timeout(timeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
    } catch (e) {
      debugPrint('[CompanyAuth] initKds optional call failed: $e');
    }
    return null;
  }

  /// Resolves the authenticated company name and city from Red Cloud APIs:
  /// 1. Device record fields (if present)
  /// 2. `api/Consignee/dynamic?GslType=1` (company master record)
  /// 3. `api/ConsigneeUnit/dynamic?id={consigneeUnit}` (branch / city)
  /// Applies city rule:
  /// - Exact city if returned by API
  /// - `HARAR` if hotel/company name contains `ras` and no city exists
  /// - Empty string otherwise
  Future<CompanyProfile> fetchCompanyProfile({
    required String baseUrl,
    Map<String, dynamic>? deviceRecord,
    Duration timeout = const Duration(seconds: 6),
  }) async {
    final normalizedUrl = LocalStorageService.normalizeServerUrl(baseUrl);
    String name = '';
    String city = '';

    String pick(Map<String, dynamic> map, List<String> keys) {
      for (final key in keys) {
        final val = map[key]?.toString().trim() ?? '';
        if (val.isNotEmpty && val.toLowerCase() != 'null') {
          return val;
        }
      }
      return '';
    }

    if (deviceRecord != null) {
      name = pick(deviceRecord, [
        'companyName',
        'branchName',
        'consigneeName',
        'brandName',
      ]);
      city = pick(deviceRecord, ['city', 'branchCity', 'companyCity']);
    }

    // Query company master record (GslType=1 = Company in Red Cloud)
    if (name.isEmpty || city.isEmpty) {
      try {
        final uri = Uri.parse(
          '$normalizedUrl/${ApiConstants.consigneeDynamicEndpoint}?GslType=1',
        );
        final res = await http.get(uri, headers: _authHeaders).timeout(timeout);
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final rows = _extractList(res.body);
          if (rows.isNotEmpty) {
            final row = rows.first;
            if (name.isEmpty) {
              name = pick(row, [
                'tradeName',
                'brandName',
                'firstName',
                'secondName',
                'name',
                'companyName',
              ]);
            }
            if (city.isEmpty) {
              city = pick(row, ['city', 'town', 'region', 'subCity']);
            }
          }
        }
      } catch (e) {
        debugPrint('[CompanyAuth] Consignee dynamic lookup skipped: $e');
      }
    }

    // Query branch unit if device has consigneeUnit ID
    final consigneeUnitId =
        int.tryParse(deviceRecord?['consigneeUnit']?.toString() ?? '') ?? 0;
    if (consigneeUnitId > 0 && (name.isEmpty || city.isEmpty)) {
      try {
        final uri = Uri.parse(
          '$normalizedUrl/${ApiConstants.consigneeUnitDynamicEndpoint}?id=$consigneeUnitId',
        );
        final res = await http.get(uri, headers: _authHeaders).timeout(timeout);
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final rows = _extractList(res.body);
          if (rows.isNotEmpty) {
            final row = rows.first;
            if (name.isEmpty) {
              name = pick(row, ['name', 'description', 'abrivation']);
            }
            if (city.isEmpty) {
              city = pick(row, ['city', 'town', 'region']);
            }
          }
        }
      } catch (e) {
        debugPrint('[CompanyAuth] ConsigneeUnit dynamic lookup skipped: $e');
      }
    }

    // Fallback city rule per user specification
    if (city.isEmpty && name.toLowerCase().contains('ras')) {
      city = 'HARAR';
    }

    return CompanyProfile(name: name, city: city);
  }

  List<Map<String, dynamic>> _extractList(String rawBody) {
    try {
      final decoded = jsonDecode(rawBody);
      final List<dynamic> list = decoded is List
          ? decoded
          : (decoded is Map && decoded['data'] is List
              ? decoded['data'] as List<dynamic>
              : const []);
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
