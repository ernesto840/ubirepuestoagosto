import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Importa tus pantallas (asegúrate de que las rutas sean correctas)
import 'package:ubirepuesto/login_screen.dart';
import 'package:ubirepuesto/client_dashboard_screen.dart'; // O la pantalla principal que quieras mostrar

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ubirepuesto',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Aquí está el cambio clave:
      home: StreamBuilder<User?>(
        // 1. Escucha si hay cambios en la autenticación
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 2. Si hay un usuario con sesión iniciada, muestra el Dashboard
          if (snapshot.hasData) {
            return const ClientDashboardScreen(); 
          }
          // 3. Si NO hay usuario, muestra la pantalla de Login
          else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}
