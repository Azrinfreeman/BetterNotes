import 'package:better_notes/data/note.dart';
import 'package:better_notes/ui/drawing_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<InkStroke>?> _openDrawing(
  WidgetTester tester,
  List<InkStroke> initial,
) async {
  List<InkStroke>? result;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await Navigator.of(context).push<List<InkStroke>>(
              MaterialPageRoute(builder: (_) => DrawingPage(initial: initial)),
            );
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  testWidgets('Back asks before discarding new drawing strokes', (
    tester,
  ) async {
    await _openDrawing(tester, const []);
    expect(find.byType(DrawingPage), findsOneWidget);

    await tester.drag(find.byType(DrawingPage), const Offset(60, 30));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Discard drawing?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(DrawingPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(DrawingPage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Back leaves immediately when nothing changed', (tester) async {
    await _openDrawing(tester, [
      InkStroke(
        color: 0xFF26232A,
        points: const [
          [0.1, 0.1],
          [0.4, 0.4],
        ],
      ),
    ]);
    expect(find.byType(DrawingPage), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(DrawingPage), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
