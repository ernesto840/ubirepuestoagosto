// search_parts_screen.dart (Versión MVP sin Subida de Imagen)

import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart'; // Ya no se necesita
import 'package:firebase_storage/firebase_storage.dart'; // Se mantiene por si se usa en otro lugar, pero no para la imagen
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'dart:io'; // Ya no se necesita
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
// TODO: Crea este archivo en el siguiente paso
// import 'package:ubirepuesto/waiting_for_offers_screen.dart';

class SearchPartsScreen extends StatefulWidget {
  const SearchPartsScreen({super.key});

  @override
  _SearchPartsScreenState createState() => _SearchPartsScreenState();
}

class _SearchPartsScreenState extends State<SearchPartsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _partNameController = TextEditingController();
  final TextEditingController _carMakeController = TextEditingController();
  final TextEditingController _carModelController = TextEditingController();
  final TextEditingController _carYearController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // XFile? _imageFile; // Eliminado
  // String? _imageUrl; // Eliminado
  Position? _currentPosition;
  bool _isLoading = false;

  @override
  void dispose() {
    _partNameController.dispose();
    _carMakeController.dispose();
    _carModelController.dispose();
    _carYearController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Future<void> _getImage(ImageSource source) async { ... } // Eliminado
  // Future<void> _uploadPhoto() async { ... } // Eliminado

  Future<bool> _handleLocationPermission() async {
    // ... (tu lógica de permisos de ubicación es correcta y no necesita cambios)
    // Solo retornamos un booleano para saber si se obtuvo el permiso
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Los servicios de ubicación están deshabilitados.')));
      return false;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Los permisos de ubicación fueron denegados.')));
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Los permisos de ubicación están permanentemente denegados.')));
      return false;
    }
    return true;
  }

  // --- LÓGICA CORREGIDA PARA ENVIAR LA SOLICITUD ---
  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: Usuario no autenticado.')));
      return;
    }

    setState(() { _isLoading = true; });

    try {
      // 1. Obtener la ubicación
      final hasPermission = await _handleLocationPermission();
      if (!hasPermission) {
        setState(() { _isLoading = false; });
        return;
      }
      _currentPosition = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      if (!mounted) return;

      // 2. Crear el documento en la colección CORRECTA ('partRequests')
      final newRequestRef = await FirebaseFirestore.instance.collection('partRequests').add({
        'clientId': user.uid,
        'partName': _partNameController.text.trim(),
        'carMake': _carMakeController.text.trim(),
        'carModel': _carModelController.text.trim(),
        'carYear': _carYearController.text.trim(),
        'description': _descriptionController.text.trim(),
        // 'imageUrl': _imageUrl, // Eliminado
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'pending',
        // 3. Guardar la ubicación como un GeoPoint (mejor práctica)
        'location': GeoPoint(_currentPosition!.latitude, _currentPosition!.longitude),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Solicitud enviada! Esperando ofertas...')),
        );
        // 4. Navegar a la pantalla de espera de ofertas
        // Navigator.push(context, MaterialPageRoute(
        //   builder: (context) => WaitingForOffersScreen(requestId: newRequestRef.id),
        // ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al enviar solicitud: $e')));
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar repuestos'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ... (todos tus TextFormFields son correctos y no necesitan cambios)
              TextFormField(controller: _partNameController, decoration: const InputDecoration(labelText: 'Nombre del repuesto', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Campo requerido' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _carMakeController, decoration: const InputDecoration(labelText: 'Marca del auto', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Campo requerido' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _carModelController, decoration: const InputDecoration(labelText: 'Modelo del auto', border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? 'Campo requerido' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _carYearController, decoration: const InputDecoration(labelText: 'Año del auto', border: OutlineInputBorder()), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Campo requerido' : null),
              const SizedBox(height: 16),
              TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Descripción (opcional)', border: OutlineInputBorder()), maxLines: 3),
              const SizedBox(height: 16.0),
              // ElevatedButton.icon para subir foto eliminado
              // if (_imageFile != null) ... (Padding para mostrar imagen eliminado)
              const SizedBox(height: 24.0),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                ),
                child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white) 
                    : const Text('Solicitar Cotización', style: TextStyle(fontSize: 18.0)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}