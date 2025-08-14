import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ClientQuotesScreen extends StatefulWidget {
  // Recibe el ID de la solicitud para saber qué ofertas escuchar
  final String? requestId; // Made nullable

  const ClientQuotesScreen({super.key, this.requestId}); // Updated constructor

  @override
  State<ClientQuotesScreen> createState() => _ClientQuotesScreenState();
}

class _ClientQuotesScreenState extends State<ClientQuotesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ofertas Recibidas'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // --- LÓGICA CORREGIDA ---
        // 1. Escucha la subcolección 'offers' DENTRO de la solicitud específica
        stream: widget.requestId != null
            ? FirebaseFirestore.instance
                .collection('partRequests')
                .doc(widget.requestId)
                .collection('offers')
                .orderBy('timestamp', descending: true)
                .snapshots()
            : FirebaseFirestore.instance // If requestId is null, fetch all quotes for the current user
                .collection('quotes') // Assuming 'quotes' collection stores all quotes
                .where('clientId', isEqualTo: 'current_user_id') // Replace with actual current user ID
                .orderBy('timestamp', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Aún no has recibido ofertas. Las tiendas cercanas han sido notificadas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ),
            );
          }

          final offers = snapshot.data!.docs;

          // 2. Construye la lista de ofertas recibidas
          return ListView.builder(
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index].data() as Map<String, dynamic>;
              final storeId = offer['storeId'] ?? '';

              // Usamos un FutureBuilder para obtener los detalles de la tienda que hizo la oferta
              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('stores').doc(storeId).get(),
                builder: (context, storeSnapshot) {
                  if (!storeSnapshot.hasData) {
                    return const ListTile(title: Text("Cargando tienda..."));
                  }
                  
                  final storeData = storeSnapshot.data!.data() as Map<String, dynamic>;
                  final storeName = storeData['businessName'] ?? 'Tienda Desconocida';

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            storeName,
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Text('Precio: \$${(offer['price'] ?? 0.0).toStringAsFixed(2)}'),
                          Text('Disponibilidad: ${offer['availability'] ?? 'N/A'}'),
                          Text('Tiempo de entrega: ${offer['deliveryTime'] ?? 'N/A'}'),
                          if (offer['description'] != null && offer['description']!.isNotEmpty)
                            Text('Descripción: ${offer['description']}'),
                          const SizedBox(height: 16.0),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: ElevatedButton(
                              onPressed: () {
                                // TODO: Implementar acción de compra o contacto
                              },
                              child: const Text('Contactar Tienda'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}