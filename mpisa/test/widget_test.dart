import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mpisa/main.dart';
import 'package:mpisa/visitor_guide.dart';

void main() {
  testWidgets('opens Visitor Mode with a Kampala briefing', (tester) async {
    await tester.pumpWidget(const MpisaApp());

    expect(find.text('Visitor Mode'), findsOneWidget);
    expect(find.text('Explore Kampala'), findsOneWidget);
    expect(find.text('Say hello'), findsOneWidget);
    expect(find.text('Source: Luganda phrasebook'), findsWidgets);

    final source = find.text('Source: Luganda phrasebook').first;
    await tester.ensureVisible(source);
    await tester.tap(source);
    await tester.pumpAndSettle();

    expect(
      find.text('https://en.wikivoyage.org/wiki/Luganda_phrasebook#Basics'),
      findsOneWidget,
    );
  });

  testWidgets('switches to Kasubi and clears the previous answer', (tester) async {
    await tester.pumpWidget(const MpisaApp());

    final question = find.widgetWithText(ActionChip, 'How do I say hello?');
    await tester.ensureVisible(question);
    await tester.tap(question);
    await tester.pumpAndSettle();
    expect(find.text('Supported guidance'), findsOneWidget);

    final area = find.byType(DropdownButtonFormField<VisitorArea>);
    await tester.ensureVisible(area);
    await tester.tap(area);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kasubi').last);
    await tester.pumpAndSettle();

    expect(find.text('Explore Kasubi'), findsOneWidget);
    expect(find.text('Learn about the Kasubi Tombs'), findsOneWidget);
    expect(find.text('Supported guidance'), findsNothing);
  });

  test('returns cited guidance for an exact supported question', () {
    final answer = answerVisitorQuestion(
      VisitorArea.kampala,
      '  HOW do I say hello?!  ',
    );
    expect(answer.status, EvidenceStatus.supported);
    expect(answer.entry?.source.publisher, contains('Wikivoyage'));
  });

  test('labels related material as limited for a narrower question', () {
    final answer = answerVisitorQuestion(
      VisitorArea.kampala,
      'How should I greet an elder at a ceremony?',
    );
    expect(answer.status, EvidenceStatus.limited);
    expect(answer.entry?.source.title, 'Luganda phrasebook');
  });

  test('withholds an answer when area or topic coverage is missing', () {
    for (final question in [
      'What are the Kasubi Tombs?',
      'What gift should I take to a wedding?',
    ]) {
      final answer = answerVisitorQuestion(VisitorArea.kampala, question);
      expect(answer.status, EvidenceStatus.insufficient);
      expect(answer.entry, isNull);
    }
  });
}
