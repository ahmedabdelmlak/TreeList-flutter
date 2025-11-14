import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:treelist/data/note_storage.dart';
import 'package:treelist/main.dart';

// Basic persistence tests for NoteStorage.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NoteStorage', () {
    late NoteStorage storage;

    setUp(() async {
      storage = NoteStorage();
      await storage.init();
      // Start clean: remove any existing notes (simulate new box state)
      await storage.saveNotes([]);
    });

    test('save & load round-trip', () async {
      final notes = [
        Note(id: 1, text: 'Parent', children: [
          Note(id: 2, text: 'Child A'),
          Note(id: 3, text: 'Child B', isCodeBlock: true),
        ])
      ];
      await storage.saveNotes(notes);
      final loaded = await storage.loadNotes();
      expect(loaded.length, 1);
      expect(loaded.first.children.length, 2);
      expect(loaded.first.children[1].isCodeBlock, true);
    });

    test('export creates file (override dir)', () async {
      final notes = [Note(id: 1, text: 'Export Me')];
      final tempDir = Directory.systemTemp.createTempSync();
      final file = await storage.exportNotes(notes, customFileName: 'test-notes', overrideDirectory: tempDir);
      expect(file, isNotNull);
      expect(await file!.exists(), true);
      final content = await file.readAsString();
      expect(content.contains('Export Me'), true);
    });

    test('import helper returns notes', () async {
      final notes = [
        Note(id: 5, text: 'Imported Root', children: [Note(id: 6, text: 'Nested')])
      ];
      final raw = jsonEncode(notes.map((e) => e.toJson()).toList());
      final decoded = storage.importNotesFromContent(raw);
      expect(decoded.length, 1);
      expect(decoded.first.children.length, 1);
      expect(decoded.first.children.first.text, 'Nested');
    });
  });
}
