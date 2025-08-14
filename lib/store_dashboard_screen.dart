// store_dashboard_screen.dart (Versión Final Corregida)

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ubirepuesto/login_screen.dart';
import 'package:ubirepuesto/profile_screen.dart';
import 'package:ubirepuesto/user_role.dart';
import 'package:ubirepuesto/quick_response_screen.dart'; // Usaremos tu pantalla existente

class StoreDashboardScreen extends StatefulWidget {
  const StoreDashboardScreen({super.key});

  @override
  _StoreDashboardScreenState createState() => _StoreDashboardScreenState();
}

class _StoreDashboardScreenState extends State<StoreDashboardScreen> {
  bool _isAvailable = true;

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitudes de Clientes'), // Título más descriptivo
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen(userRole: UserRole.store)));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Panel de Disponibilidad ---
          Card(
            margin: const EdgeInsets.all(8.0),
            elevation: 4.0,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Disponible para Cotizar:',
                    style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
                  ),
                  Switch(
                    value: _isAvailable,
                    onChanged: (bool newValue) {
                      setState(() {
                        _isAvailable = newValue;
                      });
                      // TODO: Actualizar estado en el documento de la tienda en Firestore
                    },
                  ),
                ],
              ),
            ),
          ),

          // --- Feed de Solicitudes en Tiempo Real ---
          // Esta es la parte más importante
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // 1. Escucha la colección 'partRequests' en tiempo real
              stream: FirebaseFirestore.instance
                  .collection('partRequests')
                  .where('status', isEqualTo: 'pending') // Muestra solo las pendientes
                  .snapshots(),
              builder: (context, snapshot) {
                // 2. Muestra un círculo de carga mientras los datos llegan
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 3. Maneja cualquier error que pueda ocurrir
                if (snapshot.hasError) {
                  return const Center(child: Text('Ocurrió un error al cargar las solicitudes.'));
                }

                // 4. Si no hay solicitudes, muestra un mensaje amigable
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay solicitudes de clientes por el momento.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  );
                }

                // 5. Si hay datos, construye la lista de solicitudes
                final requests = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    final requestData = request.data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: ListTile(
                        leading: const Icon(Icons.build_circle_outlined, color: Colors.blue),
                        title: Text(
                          requestData['partName'] ?? 'Repuesto no especificado',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Cliente ID: ${requestData['clientId'].substring(0, 6)}...'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          // Navega a la pantalla para hacer una oferta
                          // TODO: Crea el archivo 'make_offer_screen.dart'
                           Navigator.push(context, MaterialPageRoute(
                             builder: (context) => QuickResponseScreen(
                               requestId: request.id,
                               partName: requestData['partName'] ?? 'N/A',
                               carMake: requestData['carMake'] ?? 'N/A',
                               carModel: requestData['carModel'] ?? 'N/A',
                               carYear: requestData['carYear'] ?? 'N/A',
                             ),
                           ));
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
