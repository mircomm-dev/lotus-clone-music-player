import 'dart:io';

import 'package:file_picker/file_picker.dart';

// String? selectedDirectory;
// List<File> songFiles = [];
//
// void pickFolder() async {
//   // Opens a native folder picker
//   String? selectedPath = await FilePicker.getDirectoryPath();
//
//   if (selectedPath != null) {
//     setState(() {
//       selectedDirectory = selectedPath;
//     });
//
//     // Now scan this specific path
//     final dir = Directory(selectedPath);
//     final files = dir.listSync();
//
//     setState(() {
//       songFiles = files
//           .where((f) => f.path.endsWith('.mp3'))
//           .map((f) => File(f.path))
//           .toList();
//     });
//   }
// }



// import 'dart:io';
// import 'package:path_provider/path_provider.dart';

Future<List<File>> getSongsFromFolder() async {
  // 1. Get the directory (Example: The public Download folder on Android)
  // Note: For custom folders, you'd provide the full string path
  Directory dir = Directory('/storage/emulated/0/Download/MyCustomMusic');

  // 2. Check if directory exists
  if (await dir.exists()) {
    // 3. List all files in the directory
    List<FileSystemEntity> files = dir.listSync(recursive: false, followLinks: false);

    // 4. Filter for .mp3 files and convert to File objects
    List<File> mp3Files = files
        .where((file) => file.path.endsWith('.mp3'))
        .map((file) => File(file.path))
        .toList();

    return mp3Files;
  } else {
    return [];
  }
}