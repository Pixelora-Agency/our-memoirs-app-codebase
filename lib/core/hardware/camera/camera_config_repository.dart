import 'package:shared_preferences/shared_preferences.dart';

import 'camera_config.dart';

class CameraConfigRepository {
  static const modeKey = 'camera_mode';
  static const nameKey = 'camera_preferred_name';

  Future<CameraConfig> load() async {
    final prefs = await SharedPreferences.getInstance();
    final modeStr = prefs.getString(modeKey);

    final mode = CameraSourceType.values.firstWhere(
      (e) => e.name == modeStr,
      orElse: () => CameraSourceType.webcam,
    );

    return CameraConfig(
      sourceType: mode,
      preferredCameraName: prefs.getString(nameKey),
    );
  }

  Future<void> save(CameraConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(modeKey, config.sourceType.name);

    final name = config.preferredCameraName;
    if (name == null) {
      await prefs.remove(nameKey);
    } else {
      await prefs.setString(nameKey, name);
    }
  }
}
