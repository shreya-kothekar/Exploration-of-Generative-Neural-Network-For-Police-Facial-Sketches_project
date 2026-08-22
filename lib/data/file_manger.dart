import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileManager {
  /// Saves SVG content to a file and returns the full file path as a string.
  Future<String?> saveSvg(String svgContent, String fileName) async {
    try {
      // Get app's documents directory (internal storage path)
      final directory = await getApplicationDocumentsDirectory();

      // Full file path
      final filePath = '${directory.path}/$fileName';

      // Write the content to the file
      final file = File(filePath);
      await file.writeAsString(svgContent);

      print('SVG saved at: $filePath');
      return filePath;
    } catch (e) {
      print('Error saving SVG: $e');
      return null;
    }
  }
}
