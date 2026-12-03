import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practice/log.dart';
import 'package:practice/screens/chat_screen.dart';
import 'package:practice/theme/app_theme.dart';

void main() {
  testWidgets(
      'Log screen validates fields, saves user, navigates to Home, and ChatScreen works',
      (WidgetTester tester) async {
    String? savedName;
    String? savedMobile;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Log(
          onSaveUser: (name, mobile) async {
            savedName = name;
            savedMobile = mobile;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to ChatBox'), findsOneWidget);
    expect(find.text('Mode of Transport'), findsNothing);

    // Tapping Log In with empty fields shows validation errors.
    await tester.tap(find.text('Log In'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your mobile number'), findsOneWidget);

    // Invalid mobile length shows 10-digit validation error.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Walter White');
    await tester.enterText(fields.at(1), '12345');
    await tester.tap(find.text('Log In'));
    await tester.pump();
    expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);
    expect(savedName, isNull);

    // Valid 10-digit mobile saves name & mobile and navigates to Home.
    await tester.enterText(fields.at(1), '5551234567');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(savedName, 'Walter White');
    expect(savedMobile, '5551234567');
    expect(find.text('ChatBox'), findsOneWidget);
    expect(find.text('Walter'), findsWidgets);

    // Switch through all tabs in Home.
    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();
    expect(find.text('Missed'), findsOneWidget);

    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    expect(find.text('Trip Group'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Vault'), findsOneWidget);

    // Navigate back to Messages and open Walter's ChatScreen.
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Walter').last);
    await tester.pumpAndSettle();

    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.text('Say My Name'), findsOneWidget);

    // Send a new message and verify it renders along with the reply.
    await tester.enterText(find.byType(TextField), 'See you at 11!');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(find.text('See you at 11!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('Understood. Stay sharp.'), findsOneWidget);
  });
}
