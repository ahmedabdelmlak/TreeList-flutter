// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:treelist/main.dart';
import 'package:treelist/data/note_storage.dart';

void main() {
  testWidgets('FAB Add creates first note', (tester) async {
    WidgetsFlutterBinding.ensureInitialized();
    final storage = NoteStorage();
    await storage.init();
    await tester.pumpWidget(MyApp(storage: storage, initialNotes: const []));

    expect(find.text('No notes yet'), findsOneWidget);

    // Tap the FAB
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('No notes yet'), findsNothing);
  });
}
