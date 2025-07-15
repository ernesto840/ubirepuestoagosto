import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart'; // Import geolocator for distance calculation

class ClientQuotesScreen extends StatefulWidget {
  const ClientQuotesScreen({super.key});

  @override
  State<ClientQuotesScreen> createState() => _ClientQuotesScreenState();
}

class _ClientQuotesScreenState extends State<ClientQuotesScreen> {
  late Stream<QuerySnapshot> _quotesStream;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _quotesStream = FirebaseFirestore.instance
          .collection('quotes')
          .where('clientId', isEqualTo: user.uid)
          .orderBy('timestamp', descending: true)
          .snapshots();
    } else {
      // Handle case where user is not logged in
      _quotesStream = Stream.empty();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cotizaciones Recibidas'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _quotesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Aún no has recibido cotizaciones para este repuesto.'),
            );
          }

          final quotes = snapshot.data!.docs;

          return ListView.builder(
            itemCount: quotes.length,
            itemBuilder: (context, index) {
              final quote = quotes[index].data() as Map<String, dynamic>;
              final String storeId = quote['storeId'] ?? '';
              final String requestId = quote['requestId'] ?? '';

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('stores').doc(storeId).get(),
                builder: (context, storeSnapshot) {
                  String storeName = 'Tienda Desconocida';
                  double? storeLat, storeLon;

                  if (storeSnapshot.connectionState == ConnectionState.done &&
                      storeSnapshot.hasData &&
                      storeSnapshot.data!.exists) {
                    final storeData = storeSnapshot.data!;
                    storeName = storeData['businessName'] ?? 'Tienda Desconocida';
                    storeLat = storeData['latitude'] as double?; // Assuming latitude is stored as double
                    storeLon = storeData['longitude'] as double?; // Assuming longitude is stored as double
                  } else if (storeSnapshot.hasError) {
                    storeName = 'Error al cargar tienda';
                  }

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('requests').doc(requestId).get(),
                    builder: (context, requestSnapshot) {
                      double? clientLat, clientLon;
                      String distanceText = 'Distancia: N/A';

                      if (requestSnapshot.connectionState == ConnectionState.done &&
                          requestSnapshot.hasData &&
                          requestSnapshot.data!.exists) {
                        final requestData = requestSnapshot.data!;
                        clientLat = requestData['latitude'] as double?;
                        clientLon = requestData['longitude'] as double?;

                        if (storeLat != null && storeLon != null &&
                            clientLat != null && clientLon != null) {
                          double distanceInMeters = Geolocator.distanceBetween(
                            clientLat, clientLon, storeLat, storeLon,
                          );
                          distanceText = 'Distancia: ${(distanceInMeters / 1000).toStringAsFixed(2)} km';
                        } else {
                          distanceText = 'Distancia: Ubicación no disponible';
                        }
                      } else if (requestSnapshot.hasError) {
                        distanceText = 'Distancia: Error al cargar solicitud';
                      }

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
                              Text('Repuesto: ${quote['partName'] ?? 'N/A'}'),
                              Text('Precio: \$${(quote['price'] ?? 0.0).toStringAsFixed(2)}'),
                              Text('Disponibilidad: ${quote['availability'] ?? 'N/A'}'),
                              Text('Tiempo de entrega: ${quote['deliveryTime'] ?? 'N/A'}'),
                              Text(distanceText), // Display calculated distance
                              if (quote['description'] != null && quote['description']!.isNotEmpty)
                                Text('Descripción: ${quote['description']}'),
                              const SizedBox(height: 16.0),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: ElevatedButton(
                                  onPressed: () {
                                    // TODO: Implement buy action - navigate to chat with store or directly purchase
                                  },
                                  child: const Text('Comprar'),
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
          );
        },
      ),
    );
  }
}