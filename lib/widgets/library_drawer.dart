import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class LibraryDrawer extends StatefulWidget {
  final Function(String) onFileSelected;
  const LibraryDrawer({super.key, required this.onFileSelected});

  @override
  // ignore: no_leading_underscores_for_local_identifiers
  State<LibraryDrawer> createState() => _LibraryDrawerState();
}

class _LibraryDrawerState extends State<LibraryDrawer> {
  List<FileSystemEntity> _files = [];

  @override
  void initState() {
    super.initState();
    _loadLibraryFiles();
  }

  Future<void> _loadLibraryFiles() async {
    final appDir = await getApplicationDocumentsDirectory();
    // Get all files, filter for .mp3, and turn into a list
    setState(() {
      _files = appDir.listSync().where((entity) {
        return FileSystemEntity.isFileSync(entity.path) && 
               p.extension(entity.path).toLowerCase() == '.mp3';
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          AppBar(
            title: const Text("Local Library"),
            automaticallyImplyLeading: false,
          ),
          Expanded(
            child: _files.isEmpty
                ? const Center(child: Text("No files imported yet."))
                : ListView.builder(
                    itemCount: _files.length,
                    itemBuilder: (context, index) {
                      final file = _files[index];
                      final fileName = p.basename(file.path);
                      return ListTile(
                        leading: const Icon(Icons.music_note),
                        title: Text(fileName),
                        onTap: () {
                          // Tell main.dart which file we picked
                          widget.onFileSelected(file.path);
                          Navigator.pop(context); // Close drawer
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}