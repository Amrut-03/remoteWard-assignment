import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Reads the "User Device" column for the CSV: the hardware and OS the feedback
/// was captured on, plus the app build. Captured automatically, so reporters never
/// have to know their Android version.
///
/// Read once and cached, since none of it changes while the app runs.
class DeviceProfile {
  DeviceProfile(this._deviceInfo);

  final DeviceInfoPlugin _deviceInfo;
  Future<String>? _summary;

  Future<String> summary() => _summary ??= _read();

  Future<String> _read() async {
    final app = await PackageInfo.fromPlatform();
    final build = 'Fieldnote ${app.version} (${app.buildNumber})';
    try {
      if (Platform.isAndroid) {
        final a = await _deviceInfo.androidInfo;
        final brand = _capitalise(a.manufacturer);
        final model = a.model.toLowerCase().startsWith(a.manufacturer.toLowerCase()) ? a.model : '$brand ${a.model}';
        return '$model · Android ${a.version.release} (API ${a.version.sdkInt}) · $build';
      }
      if (Platform.isIOS) {
        final i = await _deviceInfo.iosInfo;
        return '${i.utsname.machine} · ${i.systemName} ${i.systemVersion} · $build';
      }
    } on Exception {
      // Fall through: device info is nice to have, not a reason to block a submit.
    }
    return '${Platform.operatingSystem} ${Platform.operatingSystemVersion} · $build';
  }

  static String _capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
