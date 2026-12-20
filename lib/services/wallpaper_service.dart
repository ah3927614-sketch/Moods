import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wallpaper_manager_plus/wallpaper_manager_plus.dart';

class WallpaperService {
  static String? lastError;

  static Future<bool> setMoodWallpaper(
    String assetPath, {
    int location = 1,
  }) async {
    if (!Platform.isAndroid) return false;
    lastError = null;
    try {
      final byteData = await rootBundle.load(assetPath);
      final rawBytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      final codec = await ui.instantiateImageCodec(rawBytes);
      final frame = await codec.getNextFrame();
      final pngByteData = await frame.image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      frame.image.dispose();
      codec.dispose();

      if (pngByteData == null) {
        lastError = 'PNG conversion failed';
        return false;
      }

      final tempDir = await getTemporaryDirectory();
      final baseName = assetPath.split('/').last.split('.').first;
      final file = File('${tempDir.path}/${baseName}_wallpaper.png');
      await file.writeAsBytes(
        pngByteData.buffer.asUint8List(),
        flush: true,
      );

      final dynamic wm = WallpaperManagerPlus();
      try {
        await wm.setWallpaper(file, location);
      } catch (_) {
        await wm.setWallpaper(file.path, location);
      }
      return true;
    } catch (e) {
      lastError = e.toString();
      debugPrint('Wallpaper set error: $e');
      return false;
    }
  }
}
