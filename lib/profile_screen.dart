import 'package:flutter/material.dart';
import 'package:ubirepuesto/quotation_history_screen.dart'; // Import QuotationHistoryScreen

enum UserRole {
  client,
  store,
  unknown,
}

class ProfileScreen extends StatefulWidget {
  final UserRole userRole;
  const ProfileScreen({super.key, required this.userRole});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Controllers for text fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _rubroController = TextEditingController(); // For simplicity, using text for now
  final TextEditingController _brandsController = TextEditingController(); // For simplicity, using text for now

  bool _isEditing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _locationController.dispose();
    _rubroController.dispose();
    _brandsController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Load initial data based on user role passed from constructor
    _loadUserData();
  }

  void _loadUserData() {
    // This is a placeholder. You would load real data here based on widget.userRole.
    if (widget.userRole == UserRole.client) {
      _nameController.text = 'John Doe';
      _emailController.text = 'john.doe@example.com';
      _phoneController.text = '+1234567890';
    } else if (widget.userRole == UserRole.store) {
      _businessNameController.text = 'Auto Parts Store';
      _emailController.text = 'store@example.com';
      _phoneController.text = '+0987654321';
      _locationController.text = '123 Main St';
      _rubroController.text = 'Engine Parts';
      _brandsController.text = 'Toyota, Honda';
    }
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _saveProfile() {
    // Logic to save the profile data would go here
    _toggleEditing();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: _isEditing ? _saveProfile : _toggleEditing,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            if (widget.userRole == UserRole.client) ...[
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre completo'),
                enabled: _isEditing,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Correo electrónico'),
                enabled: _isEditing,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Número de teléfono'),
                enabled: _isEditing,
                keyboardType: TextInputType.phone,
              ),
            ] else if (widget.userRole == UserRole.store) ...[
              TextField(
                controller: _businessNameController,
                decoration: const InputDecoration(labelText: 'Nombre del negocio'),
                enabled: _isEditing,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Correo electrónico'),
                enabled: _isEditing,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Número de teléfono'),
                enabled: _isEditing,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Ubicación (GPS)'),
                enabled: _isEditing,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _rubroController,
                decoration: const InputDecoration(labelText: 'Rubro de repuestos'),
                enabled: _isEditing,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _brandsController,
                decoration: const InputDecoration(labelText: 'Marcas que maneja'),
                enabled: _isEditing,
              ),
            ],
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                // Navigate to QuotationHistoryScreen
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => QuotationHistoryScreen(userRole: widget.userRole)),
                );
              },
              child: const Text('Ver Historial de Cotizaciones'),
            ),
          ],
        ),
      ),
    );
  }
}