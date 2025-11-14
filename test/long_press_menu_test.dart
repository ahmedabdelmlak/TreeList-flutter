import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:treelist/data/note_storage.dart';
import 'package:treelist/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Utility to create a simple tree: Parent -> Child
  List<Note> initialTree() => [
        Note(id: 1, text: 'Parent', children: [Note(id: 2, text: 'Child')])
      ];

  testWidgets('Long-press shows context menu with expected actions', (tester) async {
    final storage = NoteStorage();
    await storage.init();
    await tester.pumpWidget(MyApp(storage: storage, initialNotes: initialTree()));
    await tester.pumpAndSettle();

    final parentFinder = find.byKey(const ValueKey('note_1'));
    expect(parentFinder, findsOneWidget);

    // Long press on parent container.
    await tester.longPress(parentFinder);
    await tester.pumpAndSettle();

    expect(find.text('Parent'), findsWidgets); // Title + maybe text field
    // Check subset of actions
    expect(find.text('Add child'), findsOneWidget);
    expect(find.text('Move'), findsOneWidget);
    expect(find.text('Sort children A–Z'), findsOneWidget);
    expect(find.text('Collapse subtree'), findsOneWidget);
    expect(find.text('Style'), findsOneWidget);
  });

  testWidgets('Collapse/Expand action toggles label', (tester) async {
    final storage = NoteStorage();
    await storage.init();
    await tester.pumpWidget(MyApp(storage: storage, initialNotes: initialTree()));
    await tester.pumpAndSettle();

    final parentFinder = find.byKey(const ValueKey('note_1'));
    await tester.longPress(parentFinder);
    await tester.pumpAndSettle();
    expect(find.text('Collapse subtree'), findsOneWidget);

    // Tap collapse
    await tester.tap(find.text('Collapse subtree'));
    await tester.pumpAndSettle();

    // Reopen menu
    await tester.longPress(parentFinder);
    await tester.pumpAndSettle();
    expect(find.text('Expand subtree'), findsOneWidget);
  });
}
