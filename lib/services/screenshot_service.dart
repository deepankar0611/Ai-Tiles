import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Service for handling screenshot operations
/// Saves screenshots to device storage with proper naming and organization
class ScreenshotService {
  static const String _screenshotsFolder = 'ai_tiles_screenshots';

  /// Save screenshot to device storage
  /// Returns the path where the screenshot was saved
  Future<String> saveScreenshot(Uint8List imageData) async {
    try {
      // Get the application documents directory
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      
      // Create screenshots folder if it doesn't exist
      final Directory screenshotsDir = Directory(
        path.join(appDocDir.path, _screenshotsFolder),
      );
      
      if (!await screenshotsDir.exists()) {
        await screenshotsDir.create(recursive: true);
      }

      // Generate filename with timestamp
      final DateTime now = DateTime.now();
      final String timestamp = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
      final String filename = 'tile_preview_$timestamp.png';
      
      // Create the file
      final File screenshotFile = File(
        path.join(screenshotsDir.path, filename),
      );

      // Write the image data to the file
      await screenshotFile.writeAsBytes(imageData);

      return screenshotFile.path;
    } catch (e) {
      throw Exception('Failed to save screenshot: $e');
    }
  }

  /// Get all saved screenshots
  /// Returns a list of file paths
  Future<List<String>> getSavedScreenshots() async {
    try {
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final Directory screenshotsDir = Directory(
        path.join(appDocDir.path, _screenshotsFolder),
      );

      if (!await screenshotsDir.exists()) {
        return [];
      }

      final List<FileSystemEntity> files = screenshotsDir.listSync();
      final List<String> screenshotPaths = files
          .where((file) => file is File && file.path.endsWith('.png'))
          .map((file) => file.path)
          .toList();

      // Sort by modification date (newest first)
      screenshotPaths.sort((a, b) {
        final File fileA = File(a);
        final File fileB = File(b);
        return fileB.lastModifiedSync().compareTo(fileA.lastModifiedSync());
      });

      return screenshotPaths;
    } catch (e) {
      throw Exception('Failed to get saved screenshots: $e');
    }
  }

  /// Delete a specific screenshot
  Future<bool> deleteScreenshot(String filePath) async {
    try {
      final File file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Failed to delete screenshot: $e');
    }
  }

  /// Clear all saved screenshots
  Future<void> clearAllScreenshots() async {
    try {
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final Directory screenshotsDir = Directory(
        path.join(appDocDir.path, _screenshotsFolder),
      );

      if (await screenshotsDir.exists()) {
        await screenshotsDir.delete(recursive: true);
      }
    } catch (e) {
      throw Exception('Failed to clear screenshots: $e');
    }
  }

  /// Get the screenshots directory path
  Future<String> getScreenshotsDirectoryPath() async {
    final Directory appDocDir = await getApplicationDocumentsDirectory();
    return path.join(appDocDir.path, _screenshotsFolder);
  }

  /// Check if screenshots directory exists
  Future<bool> screenshotsDirectoryExists() async {
    try {
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final Directory screenshotsDir = Directory(
        path.join(appDocDir.path, _screenshotsFolder),
      );
      return await screenshotsDir.exists();
    } catch (e) {
      return false;
    }
  }
}
