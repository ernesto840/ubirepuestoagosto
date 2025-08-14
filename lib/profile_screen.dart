// profile_screen.dart (Versión Corregida)

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ubirepuesto/user_role.dart'; // Importa el enum desde su nuevo archivo
import 'package:ubirepuesto/quotation_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  final UserRole userRole;
  const ProfileScreen({super.key, required this.userRole});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Usamos un Future para cargar los datos una sola vez
  late Future<DocumentSnapshot> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData();
  }

  // Función que obtiene los datos del usuario desde Firestore
  Future<DocumentSnapshot> _fetchUserData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Si no hay usuario, retorna un Future con error
      return Future.error('Usuario no autenticado.');
    }

    // Determina de qué colección cargar los datos
    String collectionPath = widget.userRole == UserRole.client ? 'clients' : 'stores';
    return FirebaseFirestore.instance.collection(collectionPath).doc(user.uid).get();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          // El botón de editar se podría añadir dentro del FutureBuilder
          // cuando los datos ya se hayan cargado.
        ],
      ),
      // FutureBuilder es la forma correcta de manejar datos asíncronos
      body: FutureBuilder<DocumentSnapshot>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          // 1. Muestra un indicador de carga mientras espera los datos
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Muestra un error si algo falló
          if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('No se pudieron cargar los datos del perfil.'));
          }

          // 3. Si los datos llegaron correctamente, los muestra
          final userData = snapshot.data!.data() as Map<String, dynamic>;

          // Ahora puedes usar los datos para llenar los campos
          // Por ejemplo:
          final email = userData['email'] ?? 'No disponible';
          final phone = userData['phone'] ?? 'No disponible';

          if (widget.userRole == UserRole.client) {
            final fullName = userData['fullName'] ?? 'No disponible';
            return _buildClientProfile(fullName, email, phone);
          } else {
            final businessName = userData['businessName'] ?? 'No disponible';
            return _buildStoreProfile(businessName, email, phone);
          }
        },
      ),
    );
  }

  // Widget para construir el perfil del cliente
  Widget _buildClientProfile(String name, String email, String phone) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        ListTile(title: const Text('Nombre Completo'), subtitle: Text(name)),
        ListTile(title: const Text('Correo Electrónico'), subtitle: Text(email)),
        ListTile(title: const Text('Teléfono'), subtitle: Text(phone)),
        // Puedes añadir más campos y la lógica de edición aquí
      ],
    );
  }

  // Widget para construir el perfil de la tienda
  Widget _buildStoreProfile(String businessName, String email, String phone) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        ListTile(title: const Text('Nombre del Negocio'), subtitle: Text(businessName)),
        ListTile(title: const Text('Correo Electrónico'), subtitle: Text(email)),
        ListTile(title: const Text('Teléfono'), subtitle: Text(phone)),
        // Puedes añadir más campos y la lógica de edición aquí
      ],
    );
  }
}
