import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart'; // Import geolocator

class SearchPartsScreen extends StatefulWidget {
  const SearchPartsScreen({super.key});

  @override
  _SearchPartsScreenState createState() => _SearchPartsScreenState();
}

class _SearchPartsScreenState extends State<SearchPartsScreen> {
  final TextEditingController _partNameController = TextEditingController();
  final TextEditingController _carMakeController = TextEditingController();
  final TextEditingController _carModelController = TextEditingController();
  final TextEditingController _carYearController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  XFile? _imageFile;
  String? _imageUrl;
  Position? _currentPosition; // To store client's current location

  @override
  void dispose() {
    _partNameController.dispose();
    _carMakeController.dispose();
    _carModelController.dispose();
    _carYearController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _uploadPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageFile = image;
      });

      try {
        File file = File(image.path);
        String fileName = 'part_images/${DateTime.now().millisecondsSinceEpoch}_${image.name}';
        UploadTask uploadTask = FirebaseStorage.instance.ref().child(fileName).putFile(file);
        TaskSnapshot snapshot = await uploadTask;
        String downloadUrl = await snapshot.ref.getDownloadURL();
        setState(() {
          _imageUrl = downloadUrl;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Imagen subida exitosamente!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al subir imagen: $e')),
          );
        }
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Los servicios de ubicación están deshabilitados.')),
        );
      }
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Los permisos de ubicación fueron denegados.')),
          );
        }
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Los permisos de ubicación están permanentemente denegados. No podemos solicitar permisos.')),
        );
      }
      return Future.error('Location permissions are permanently denied, we cannot request permissions.');
    }

    _currentPosition = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ubicación obtenida exitosamente!')),
      );
    }
  }

  void _submitRequest() async {
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Usuario no autenticado.')),
      );
      return;
    }

    if (_partNameController.text.isEmpty ||
        _carMakeController.text.isEmpty ||
        _carModelController.text.isEmpty ||
        _carYearController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, completa todos los campos requeridos.')),
      );
      return;
    }

    // Get client's current location before submitting the request
    await _getCurrentLocation();
    if (_currentPosition == null) {
      // If location could not be obtained, inform the user and stop
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo obtener la ubicación. Por favor, intenta de nuevo.')),
        );
      }
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('requests').add({
        'clientId': user.uid,
        'partName': _partNameController.text.trim(),
        'carMake': _carMakeController.text.trim(),
        'carModel': _carModelController.text.trim(),
        'carYear': _carYearController.text.trim(),
        'description': _descriptionController.text.trim(),
        'imageUrl': _imageUrl,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'pending',
        'latitude': _currentPosition!.latitude, // Save client's latitude
        'longitude': _currentPosition!.longitude, // Save client's longitude
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Solicitud de cotización enviada exitosamente!')),
        );
        _partNameController.clear();
        _carMakeController.clear();
        _carModelController.clear();
        _carYearController.clear();
        _descriptionController.clear();
        setState(() {
          _imageFile = null;
          _imageUrl = null;
          _currentPosition = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar solicitud: $e')),
        );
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
        child: ListView(
          children: [
            TextField(
              controller: _partNameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del repuesto',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: _carMakeController,
              decoration: const InputDecoration(
                labelText: 'Marca del auto',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: _carModelController,
              decoration: const InputDecoration(
                labelText: 'Modelo del auto',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: _carYearController,
              decoration: const InputDecoration(
                labelText: 'Año del auto',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16.0),
            ElevatedButton.icon(
              onPressed: _uploadPhoto,
              icon: const Icon(Icons.camera_alt),
              label: Text(_imageFile == null ? 'Subir foto' : 'Cambiar foto (Subida)'),
            ),
            if (_imageFile != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Image.file(
                  File(_imageFile!.path),
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 24.0),
            ElevatedButton(
              onPressed: _submitRequest,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
              ),
              child: const Text(
                'Solicitar Cotización',
                style: TextStyle(fontSize: 18.0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}