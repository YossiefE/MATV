import 'dart:developer';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:matv_app/core/config/api.constants.dart';
import 'package:matv_app/core/config/app.config.dart';

/// Retrieves the device IMEI / Android ID matching `kds_v2` interop behavior,
/// with graceful fallbacks for debug mode, web, and desktop environments.
class DeviceInfoService {
  static const MethodChannel _channel =
      MethodChannel(ApiConstants.deviceChannel);

  Future<String> getDeviceImei() async {
    if (kDebugMode && !kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Allow real native ID in release; return test IMEI in debug mode like kds_v2
      try {
        final nativeId = await _invokeNativeImei();
        if (nativeId != null && nativeId.trim().isNotEmpty) {
          return nativeId.trim();
        }
      } catch (_) {}
      return AppConfig.testDeviceImei;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final nativeId = await _invokeNativeImei();
      if (nativeId != null && nativeId.trim().isNotEmpty) {
        return nativeId.trim();
      }
      try {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        if (androidInfo.id.isNotEmpty) return androidInfo.id;
      } catch (e) {
        log('DeviceInfoService androidInfo fallback failed: $e');
      }
    }

    if (kDebugMode) {
      return AppConfig.testDeviceImei;
    }

    try {
      final plugin = DeviceInfoPlugin();
      if (kIsWeb) {
        final web = await plugin.webBrowserInfo;
        return web.userAgent?.hashCode.toRadixString(16) ??
            AppConfig.testDeviceImei;
      }
      if (defaultTargetPlatform == TargetPlatform.windows) {
        final win = await plugin.windowsInfo;
        return win.deviceId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
      }
      if (defaultTargetPlatform == TargetPlatform.linux) {
        final linux = await plugin.linuxInfo;
        return linux.machineId ?? AppConfig.testDeviceImei;
      }
    } catch (e) {
      log('DeviceInfoService fallback error: $e');
    }

    return AppConfig.testDeviceImei;
  }

  Future<String?> _invokeNativeImei() async {
    try {
      final result = await _channel
          .invokeMethod<dynamic>(ApiConstants.getDeviceImeiMethod);
      if (result is String && result.trim().isNotEmpty && result != 'null') {
        return result.trim();
      }
    } catch (e) {
      log('Native getDeviceIMEI channel error: $e');
    }
    return null;
  }
}
