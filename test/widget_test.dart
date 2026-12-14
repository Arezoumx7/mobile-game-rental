import 'package:board_game_rental/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MeepleGo splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: BoardGameRentalApp(),
      ),
    );

    expect(find.text('MeepleGo'), findsOneWidget);
    expect(find.byIcon(Icons.casino_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Login Akun'), findsOneWidget);
  });
}
