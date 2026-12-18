import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chatbox/main.dart';

void main() {
  testWidgets('renders the chat workspace', (WidgetTester tester) async {
    await tester.pumpWidget(const ChatboxApp());

    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Jamie Morgan'), findsWidgets);
    expect(find.text('The new flows are looking great!'), findsWidgets);
    expect(find.text('Write a message...'), findsOneWidget);
  });

  testWidgets('sends a new message', (WidgetTester tester) async {
    await tester.pumpWidget(const ChatboxApp());

    await tester.enterText(find.byType(TextField).last, 'Looks ready to ship!');
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pump();

    expect(find.text('Looks ready to ship!'), findsWidgets);
  });
}
