import 'dart:io';

import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

abstract final class LiquidGlassUtils {
  static const int minSupportedMajorVersion = 26;

  static bool _isSupported = false;
  static bool? _isSupportedOverride;
  static bool? _isActiveOverride;

  static bool get isSupported => _isSupportedOverride ?? _isSupported;

  static bool get isActive =>
      _isActiveOverride ?? (isSupported && Pref.enableLiquidGlass);

  /// Parses the major version number from an OS version string such as
  /// `'26.0'`, `'26.1.2'`, or `'18.5'`. Returns `0` for empty or invalid input.
  static int parseMajorVersion(String version) {
    final trimmed = version.trim();
    if (trimmed.isEmpty) return 0;
    final dotIndex = trimmed.indexOf('.');
    final majorStr = dotIndex == -1 ? trimmed : trimmed.substring(0, dotIndex);
    return int.tryParse(majorStr) ?? 0;
  }

  static Future<void> init() async {
    if (!Platform.isIOS) {
      _isSupported = false;
      return;
    }
    try {
      final info = await DeviceInfoPlugin().iosInfo;
      _isSupported =
          parseMajorVersion(info.systemVersion) >= minSupportedMajorVersion;
    } catch (e) {
      _isSupported = false;
      if (kDebugMode) debugPrint('LiquidGlassUtils init: $e');
    }
  }

  @visibleForTesting
  static void setTestOverrides({
    bool? isSupported,
    bool? isActive,
  }) {
    _isSupportedOverride = isSupported;
    _isActiveOverride = isActive;
  }

  @visibleForTesting
  static void resetTestOverrides() {
    _isSupportedOverride = null;
    _isActiveOverride = null;
    _isSupported = false;
  }
}
