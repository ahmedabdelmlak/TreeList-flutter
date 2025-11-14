import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treelist/data/note_storage.dart';
import 'package:treelist/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<Note> tree() => [
        Note(id: 1, text: 'Parent', children: [Note(id: 2, text: 'Child')])
      ];

  testWidgets('Swipe left opens actions sheet', (tester) async {
    final storage = NoteStorage();
    await storage.init();
    await tester.pumpWidget(MyApp(storage: storage, initialNotes: tree()));
    await tester.pumpAndSettle();

    final parent = find.byKey(const ValueKey('note_1'));
    expect(parent, findsOneWidget);

    // Drag left (negative dx)
    await tester.drag(parent, const Offset(-250, 0));
    await tester.pumpAndSettle();

    // Bottom sheet should appear with Actions like 'Add child'
    expect(find.text('Add child'), findsOneWidget);
    expect(find.text('Move'), findsOneWidget);
  });
}
