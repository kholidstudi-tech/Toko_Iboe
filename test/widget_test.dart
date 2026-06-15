// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:toko_iboe/widgets/category_chip.dart';

void main() {
  testWidgets('renders selected category chip', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CategoryChip(
              label: 'Semua',
              isSelected: true,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Semua'), findsOneWidget);
    expect(find.byType(CategoryChip), findsOneWidget);
  });
}
