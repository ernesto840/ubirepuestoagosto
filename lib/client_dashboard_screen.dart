import 'package:flutter/material.dart';
import 'package:ubirepuesto/search_parts_screen.dart'; // Import the SearchPartsScreen
import 'package:ubirepuesto/client_quotes_screen.dart'; // Import ClientQuotesScreen
import 'package:ubirepuesto/quotation_history_screen.dart'; // Import QuotationHistoryScreen
import 'package:ubirepuesto/profile_screen.dart'; // Import ProfileScreen
import 'package:ubirepuesto/user_role.dart'; // Import UserRole enum directly
import 'package:firebase_auth/firebase_auth.dart'; // Import FirebaseAuth
import 'package:ubirepuesto/login_screen.dart'; // Import LoginScreen

class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({super.key});

  @override
  _ClientDashboardScreenState createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  int _selectedIndex = 0;

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    // After logging out, navigate to the LoginScreen
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    switch (index) {
      case 0: // Inicio - Stay on current screen
        break;
      case 1: // Mensajes (para cotizaciones recibidas)
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ClientQuotesScreen()), // No requestId needed here as it's nullable
        );
        break;
      case 2: // Historial de Cotizaciones (anteriormente Perfil)
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => QuotationHistoryScreen(userRole: UserRole.client)),
        );
        break;
      case 3: // Perfil real
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfileScreen(userRole: UserRole.client)),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio Cliente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout), // Logout icon
            onPressed: _logout, // Call the logout method
          ),
        ],
      ),
      body: Center(
        child: _selectedIndex == 0
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Bienvenido, ¿qué necesitas hoy?',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SearchPartsScreen()),
                      );
                    },
                    icon: const Icon(Icons.build_circle_outlined, size: 28), // Icon for parts
                    label: const Text('Necesito un repuesto', style: TextStyle(fontSize: 20)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                    ),
                  ),
                ],
              )
            : Container(), // Other sections will be handled by navigation
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message),
            label: 'Cotizaciones Recibidas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed, // Use fixed type to show all labels
      ),
    );
  }
}