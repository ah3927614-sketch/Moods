import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wallpaper_manager_plus/wallpaper_manager_plus.dart';

class WallpaperService {
  static Future<bool> setMoodWallpaper(
    String assetPath, {
    int location = WallpaperManagerPlus.HOME_SCREEN,
  }) async {
    if (!Platform.isAndroid) return false;
    try {
      final byteData = await rootBundle.load(assetPath);
      final tempDir = await getTemporaryDirectory();
      final fileName = assetPath.split('/').last;
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(
        byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        ),
        flush: true,
      );
      await WallpaperManagerPlus().setWallpaper(file.path, location);
      return true;
    } catch (e) {
      debugPrint('Wallpaper set error: $e');
      return false;
    }
  }
}
