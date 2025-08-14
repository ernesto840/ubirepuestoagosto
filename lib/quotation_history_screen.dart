import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ubirepuesto/profile_screen.dart'; // Import ProfileScreen
import 'package:ubirepuesto/user_role.dart'; // Import UserRole enum

class QuotationHistoryScreen extends StatefulWidget {
  final UserRole userRole;

  const QuotationHistoryScreen({super.key, required this.userRole});

  @override
  _QuotationHistoryScreenState createState() => _QuotationHistoryScreenState();
}

class _QuotationHistoryScreenState extends State<QuotationHistoryScreen> {
  late Stream<QuerySnapshot> _clientRequestsStream;
  late Stream<QuerySnapshot> _clientQuotesStream;
  late Stream<QuerySnapshot> _storeNotificationsStream;
  late Stream<QuerySnapshot> _storeSentQuotesStream;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      if (widget.userRole == UserRole.client) {
        _clientRequestsStream = FirebaseFirestore.instance
            .collection('requests')
            .where('clientId', isEqualTo: user.uid)
            .orderBy('timestamp', descending: true)
            .snapshots();

        _clientQuotesStream = FirebaseFirestore.instance
            .collection('quotes')
            .where('clientId', isEqualTo: user.uid)
            .orderBy('timestamp', descending: true)
            .snapshots();
      } else if (widget.userRole == UserRole.store) {
        _storeNotificationsStream = FirebaseFirestore.instance
            .collection('requests') // Store notifications are essentially requests that match their criteria
            // For simplicity, we'll fetch all requests and filter later or add a specific query later
            .orderBy('timestamp', descending: true)
            .snapshots();

        _storeSentQuotesStream = FirebaseFirestore.instance
            .collection('quotes')
            .where('storeId', isEqualTo: user.uid)
            .orderBy('timestamp', descending: true)
            .snapshots();
      }
    } else {
      // Handle case where user is not logged in
      _clientRequestsStream = Stream.empty();
      _clientQuotesStream = Stream.empty();
      _storeNotificationsStream = Stream.empty();
      _storeSentQuotesStream = Stream.empty();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.userRole == UserRole.client
              ? 'Historial de Cotizaciones (Cliente)'
              : 'Historial de Cotizaciones (Tienda)',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: widget.userRole == UserRole.client ? _buildClientHistory() : _buildStoreHistory(),
      ),
    );
  }

  Widget _buildClientHistory() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mis Solicitudes', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8.0),
          StreamBuilder<QuerySnapshot>(
            stream: _clientRequestsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No hay solicitudes.'));
              }

              final requests = snapshot.data!.docs;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final request = requests[index].data() as Map<String, dynamic>;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    child: ListTile(
                      title: Text(request['partName'] ?? 'N/A'),
                      subtitle: Text(
                          '''Vehículo: ${request['carMake']} ${request['carModel']} (${request['carYear']})
Estado: ${request['status']}'''
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        // TODO: Navigate to detailed request view
                      },
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 20.0),
          Text('Cotizaciones Recibidas', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8.0),
          StreamBuilder<QuerySnapshot>(
            stream: _clientQuotesStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No hay cotizaciones recibidas.'));
              }

              final quotes = snapshot.data!.docs;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: quotes.length,
                itemBuilder: (context, index) {
                  final quote = quotes[index].data() as Map<String, dynamic>;
                  final String storeId = quote['storeId'] ?? '';

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('stores').doc(storeId).get(),
                    builder: (context, storeSnapshot) {
                      String storeName = 'Tienda Desconocida';
                      if (storeSnapshot.connectionState == ConnectionState.done &&
                          storeSnapshot.hasData &&
                          storeSnapshot.data!.exists) {
                        storeName = storeSnapshot.data!['businessName'] ?? 'Tienda Desconocida';
                      } else if (storeSnapshot.hasError) {
                        storeName = 'Error al cargar tienda';
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8.0),
                        child: ListTile(
                          title: Text('De $storeName - Precio: \$${(quote['price'] ?? 0.0).toStringAsFixed(2)}'),
                          subtitle: Text(
                              '''Repuesto: ${quote['partName'] ?? 'N/A'}
Disponibilidad: ${quote['availability'] ?? 'N/A'}
Tiempo de entrega: ${quote['deliveryTime'] ?? 'N/A'}'''
                          ),
                          trailing: ElevatedButton(
                            onPressed: () {
                              // TODO: Implement buy action
                            },
                            child: const Text('Comprar'),
                          ),
                          onTap: () {
                            // TODO: Navigate to detailed quote view
                          },
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStoreHistory() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Notificaciones Recibidas', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8.0),
          StreamBuilder<QuerySnapshot>(
            stream: _storeNotificationsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No hay notificaciones recibidas.'));
              }

              final requests = snapshot.data!.docs;
              final String currentStoreId = FirebaseAuth.instance.currentUser!.uid;

              // Filter requests by distance and rubros/vehicle types here (if client-side filtering is desired, otherwise this should be done in a backend function)
              // For now, let's assume a backend function would have already filtered and only relevant requests arrive here.
              // If not, you'd need to fetch store's details (rubros, vehicle types, location) and then filter requests by location and type.
              // For demonstration, I'll just display all requests for now.

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final request = requests[index].data() as Map<String, dynamic>;
                  final String clientId = request['clientId'] ?? '';

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('clients').doc(clientId).get(),
                    builder: (context, clientSnapshot) {
                      String clientName = 'Cliente Desconocido';
                      if (clientSnapshot.connectionState == ConnectionState.done &&
                          clientSnapshot.hasData &&
                          clientSnapshot.data!.exists) {
                        clientName = clientSnapshot.data!['fullName'] ?? 'Cliente Desconocido';
                      } else if (clientSnapshot.hasError) {
                        clientName = 'Error al cargar cliente';
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8.0),
                        child: ListTile(
                          title: Text('Solicitud de $clientName'),
                          subtitle: Text(
                              '''Repuesto: ${request['partName'] ?? 'N/A'}
Vehículo: ${request['carMake'] ?? 'N/A'} ${request['carModel'] ?? 'N/A'} (${request['carYear'] ?? 'N/A'})'''
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            // TODO: Navigate to view and respond to notification
                            // This navigation should take the user to QuickResponseScreen
                          },
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
          const SizedBox(height: 20.0),
          Text('Cotizaciones Enviadas', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8.0),
          StreamBuilder<QuerySnapshot>(
            stream: _storeSentQuotesStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text('No hay cotizaciones enviadas.'));
              }

              final sentQuotes = snapshot.data!.docs;
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sentQuotes.length,
                itemBuilder: (context, index) {
                  final sentQuote = sentQuotes[index].data() as Map<String, dynamic>;
                  final String clientId = sentQuote['clientId'] ?? '';

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('clients').doc(clientId).get(),
                    builder: (context, clientSnapshot) {
                      String clientName = 'Cliente Desconocido';
                      if (clientSnapshot.connectionState == ConnectionState.done &&
                          clientSnapshot.hasData &&
                          clientSnapshot.data!.exists) {
                        clientName = clientSnapshot.data!['fullName'] ?? 'Cliente Desconocido';
                      } else if (clientSnapshot.hasError) {
                        clientName = 'Error al cargar cliente';
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8.0),
                        child: ListTile(
                          title: Text(
                              'Para $clientName - Precio: \$${(sentQuote['price'] ?? 0.0).toStringAsFixed(2)}'),
                          subtitle: Text(
                              '''Repuesto: ${sentQuote['partName'] ?? 'N/A'}
Estado: ${sentQuote['status'] ?? 'N/A'}'''
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            // TODO: Navigate to view sent quote details
                          },
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}