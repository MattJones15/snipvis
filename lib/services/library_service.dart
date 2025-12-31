import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class LibraryService {
  // 1. Pick and save the file to the local app library
  Future<File?> importMp3() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3'],
    );

    if (result != null) {
      File originalFile = File(result.files.single.path!);
      
      // Get the app's permanent folder
      Directory appDir = await getApplicationDocumentsDirectory();
      String fileName = p.basename(originalFile.path);
      String targetPath = p.join(appDir.path, fileName);

      // Copy the file to the local library
      return await originalFile.copy(targetPath);
    }
    return null;
  }
}