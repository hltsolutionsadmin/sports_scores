import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';

class PermissionsService {
  Future<bool> ensureRecordingPermissions({bool audio = false}) async {
    if (kIsWeb) return true;

    PermissionStatus micStatus = PermissionStatus.granted;
    if (audio) {
      micStatus = await Permission.microphone.request();
      if (micStatus.isPermanentlyDenied) {
        await openAppSettings();
        return false;
      }
      if (!micStatus.isGranted) return false;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      final storageStatus = await Permission.storage.request();
      if (storageStatus.isPermanentlyDenied) {
        await openAppSettings();
        return false;
      }
      if (!storageStatus.isGranted) return false;
    }

    return true;
  }
}
