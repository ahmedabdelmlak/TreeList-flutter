import 'dart:convert';
import 'dart:io';

// These imports resolve after running `flutter pub get`
import 'package:file_picker/file_picker.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../main.dart'; // Uses Note model definition

/// Handles persistence of notes in a local Hive box and import/export.
class NoteStorage {
  static const _boxName = 'notes_box_v1';
  static const _key = 'notes_json';

  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  Future<List<Note>> loadNotes() async {
    final raw = _box.get(_key) as String?;
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Note.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveNotes(List<Note> notes) async {
    final encoded = jsonEncode(notes.map((e) => e.toJson()).toList());
    await _box.put(_key, encoded);
  }

  /// Export notes to a JSON file. User chooses directory (where supported).
  /// Falls back to app docs directory. For tests, an [overrideDirectory] may be supplied.
  Future<File?> exportNotes(
    List<Note> notes, {
    String? customFileName,
    Directory? overrideDirectory,
  }) async {
    final now = DateTime.now();
    final ts = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}-${now.minute.toString().padLeft(2, '0')}-${now.second.toString().padLeft(2, '0')}';
  final baseName = customFileName ?? 'super-list-notes';
  final fileName = '${baseName}_$ts.json';

    String? dirPath;
    if (overrideDirectory != null) {
      dirPath = overrideDirectory.path;
    } else {
      try {
        dirPath = await FilePicker.platform.getDirectoryPath();
      } catch (_) {
        dirPath = null; // Some platforms may not support
      }
      if (dirPath == null) {
        final docs = await getApplicationDocumentsDirectory();
        dirPath = docs.path;
      }
    }

  final separator = Platform.pathSeparator;
  final file = File('${dirPath.endsWith(separator) ? dirPath : dirPath + separator}$fileName');
    final jsonStr = jsonEncode(notes.map((e) => e.toJson()).toList());
    await file.writeAsString(jsonStr);
    return file;
  }

  /// Import notes from a picked JSON file. Returns parsed notes or empty list.
  Future<List<Note>> importNotes() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (result == null || result.files.isEmpty) return [];
    final path = result.files.single.path;
    if (path == null) return [];
    final file = File(path);
    final content = await file.readAsString();
    try {
      final list = jsonDecode(content) as List<dynamic>;
      return list.map((e) => Note.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Helper for tests: decode notes from a raw JSON string (an array of note objects).
  List<Note> importNotesFromContent(String content) {
    try {
      final list = jsonDecode(content) as List<dynamic>;
      return list.map((e) => Note.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  /// List all JSON documents in the app's documents directory.
  /// Optionally filter by [namePrefix].
  Future<List<File>> listLocalJsonDocuments({String? namePrefix}) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final files = <File>[];
    await for (final entity in docsDir.list()) {
      if (entity is File && entity.path.toLowerCase().endsWith('.json')) {
        if (namePrefix == null ||
            entity.uri.pathSegments.last.startsWith(namePrefix)) {
          files.add(entity);
        }
      }
    }
    // Sort newest first by modified time
    files.sort((a, b) {
      final am = a.lastModifiedSync();
      final bm = b.lastModifiedSync();
      return bm.compareTo(am);
    });
    return files;
  }

  /// Load notes from an arbitrary JSON file previously exported.
  Future<List<Note>> loadNotesFromFile(File file) async {
    try {
      final content = await file.readAsString();
      return importNotesFromContent(content);
    } catch (_) {
      return [];
    }
  }

  /// Write a non-timestamped snapshot file so the current document shows up
  /// in the documents browser. Overwrites existing file.
  Future<File?> writeSnapshotFile(List<Note> notes, {String? customFileName}) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final base = customFileName ?? 'super-list-notes';
      final file = File('${docs.path}${Platform.pathSeparator}$base.json');
      final jsonStr = jsonEncode(notes.map((e) => e.toJson()).toList());
      await file.writeAsString(jsonStr);
      return file;
    } catch (_) {
      return null;
    }
  }
}
