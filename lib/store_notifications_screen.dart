import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ubirepuesto/quick_response_screen.dart'; // Import the QuickResponseScreen

class StoreNotificationsScreen extends StatefulWidget {
  const StoreNotificationsScreen({super.key});

  @override
  _StoreNotificationsScreenState createState() => _StoreNotificationsScreenState();
}

class _StoreNotificationsScreenState extends State<StoreNotificationsScreen> {
  late Stream<QuerySnapshot> _requestsStream;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // In a real application, this query would be much more sophisticated,
      // likely involving a Firebase Cloud Function that performs geospatial queries
      // to find requests within a certain radius of the store and filters by
      // store's registered 'rubros' and 'vehicleTypes'.
      // For demonstration, we will just fetch all requests for now.
      _requestsStream = FirebaseFirestore.instance
          .collection('requests')
          .orderBy('timestamp', descending: true)
          .snapshots();
    } else {
      _requestsStream = Stream.empty();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones de Repuestos'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _requestsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay notificaciones de repuestos.'),
            );
          }

          final requests = snapshot.data!.docs;

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index].data() as Map<String, dynamic>;
              final requestId = requests[index].id; // Get the document ID as requestId
              final double? clientLat = request['latitude'] as double?;
              final double? clientLon = request['longitude'] as double?;

              String locationText = 'Ubicación del cliente: No disponible';
              if (clientLat != null && clientLon != null) {
                locationText = 'Ubicación del cliente: Lat ${clientLat.toStringAsFixed(4)}, Lon ${clientLon.toStringAsFixed(4)}';
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Repuesto: ${request['partName'] ?? 'N/A'}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Vehículo: ${request['carMake'] ?? 'N/A'} ${request['carModel'] ?? 'N/A'} (${request['carYear'] ?? 'N/A'})'),
                      const SizedBox(height: 4),
                      Text('Descripción: ${request['description'] ?? 'N/A'}'),
                      Text(locationText), // Display client's location
                      if (request['imageUrl'] != null && request['imageUrl']!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Center(
                          child: Image.network(
                            request['imageUrl']!,
                            height: 150,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.broken_image, size: 150);
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: ElevatedButton(
                          onPressed: () {
                            // Navigate to the QuickResponseScreen, passing the notification details
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QuickResponseScreen(
                                  requestId: requestId,
                                  partName: request['partName'] as String,
                                  carMake: request['carMake'] as String,
                                  carModel: request['carModel'] as String,
                                  carYear: request['carYear'] as String,
                                ),
                              ),
                            );
                          },
                          child: const Text('Responder'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
