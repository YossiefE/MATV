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
  final int? statusCode;
  final String message;
  final String? baseUrl;
  final Map<String, dynamic>? initData;

  const ServerAuthResult({
    required this.success,
    required this.message,
    this.isUnauthorized = false,
    this.statusCode,
    this.baseUrl,
    this.initData,
  });
}

/// Company API authentication & server verification service.
/// Ports the exact auth header and probe sequence from `kds_v2`:
/// 1. `GET {baseUrl}/api/CommonLibrary/server-time` with `x-api-key`
/// 2. `GET {baseUrl}` root endpoint check (fallback)
/// 3. `GET {baseUrl}/api/KDS/initKds?imei={imei}&oldOrderIds=-1` (best-effort device init)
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

  /// Verifies reachability and API key authentication for the given [baseUrl]
  /// and optional [imei]. Never throws — always returns a [ServerAuthResult].
  Future<ServerAuthResult> authenticateServer({
    required String baseUrl,
    required String imei,
    String? displayLabel,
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

    // 1. Primary check: Red Cloud Main API server-time endpoint
    try {
      final res = await http
          .get(
            Uri.parse('$normalizedUrl/${ApiConstants.serverTimeEndpoint}'),
            headers: _authHeaders,
          )
          .timeout(timeout);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final initData = await _tryInitDevice(
          normalizedUrl: normalizedUrl,
          imei: imei,
          timeout: timeout,
        );
        return ServerAuthResult(
          success: true,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          initData: initData,
          message: 'Connected to Red Cloud API at $label',
        );
      }

      if (res.statusCode == 401 || res.statusCode == 403) {
        return ServerAuthResult(
          success: false,
          isUnauthorized: true,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          message: 'Authentication failed (HTTP ${res.statusCode}) at $label.',
        );
      }

      debugPrint(
        '[CompanyAuth] server-time returned HTTP ${res.statusCode} for $label',
      );
    } on TimeoutException {
      debugPrint('[CompanyAuth] server-time timed out for $label');
    } catch (e) {
      debugPrint('[CompanyAuth] server-time probe failed: $e');
    }

    // 2. Fallback: root API endpoint (matches kds_v2 QueueServerConfigViewModel)
    try {
      final res = await http
          .get(Uri.parse(normalizedUrl), headers: _authHeaders)
          .timeout(timeout);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        String message = 'Connected to server at $label';
        try {
          final body = jsonDecode(res.body);
          if (body is Map && body['message'] != null) {
            message = body['message'].toString();
          }
        } catch (_) {
          // Non-JSON 2xx still indicates a live server.
        }
        return ServerAuthResult(
          success: true,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          message: message,
        );
      }

      if (res.statusCode == 401 || res.statusCode == 403) {
        return ServerAuthResult(
          success: false,
          isUnauthorized: true,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          message: 'Authentication failed (HTTP ${res.statusCode}) at $label.',
        );
      }

      return ServerAuthResult(
        success: false,
        statusCode: res.statusCode,
        baseUrl: normalizedUrl,
        message: 'Server returned HTTP ${res.statusCode} at $label.',
      );
    } on TimeoutException {
      debugPrint('[CompanyAuth] root probe timed out for $label');
    } catch (e) {
      debugPrint('[CompanyAuth] root probe failed: $e');
    }

    // 3. Fallback: /health endpoint (matches kds_v2 offline server probe)
    try {
      final res = await http
          .get(
            Uri.parse('$normalizedUrl/${ApiConstants.healthEndpoint}'),
            headers: _authHeaders,
          )
          .timeout(const Duration(seconds: 5));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return ServerAuthResult(
          success: true,
          statusCode: res.statusCode,
          baseUrl: normalizedUrl,
          message: 'Connected to local server at $label',
        );
      }
    } catch (e) {
      debugPrint('[CompanyAuth] health probe failed: $e');
    }

    return ServerAuthResult(
      success: false,
      baseUrl: normalizedUrl,
      message:
          'Could not reach $label. Verify the IP, port, and network connection.',
    );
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
}
