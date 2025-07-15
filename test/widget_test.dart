import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ubirepuesto/login_screen.dart';
import 'package:ubirepuesto/main.dart';
import 'firebase_mock.dart';

void main() {
  setupFirebaseCoreMocks();

  setUpAll(() async {
    await Firebase.initializeApp();
  });
  testWidgets('Login screen UI elements test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the LoginScreen is being displayed.
    expect(find.byType(LoginScreen), findsOneWidget);

    // Verify the title of the AppBar.
    expect(find.text('Iniciar Sesión'), findsNWidgets(2));

    // Verify the email and password fields are present.
    expect(find.widgetWithText(TextFormField, 'Ingrese su correo electrónico'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Ingrese su contraseña'), findsOneWidget);

    // Verify the login button is present.
    expect(find.widgetWithText(ElevatedButton, 'Iniciar Sesión'), findsOneWidget);
  });
}
