import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ubirepuesto/store_dashboard_screen.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart'; // Import for multi-select
import 'package:ubirepuesto/login_screen.dart'; // Import the login screen

class StoreRegistrationScreen extends StatefulWidget {
  const StoreRegistrationScreen({super.key});

  @override
  _StoreRegistrationScreenState createState() => _StoreRegistrationScreenState();
}

class _StoreRegistrationScreenState extends State<StoreRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _brandsController = TextEditingController();
  List<String> _selectedRubros = [];
  final List<String> _selectedVehicleTypes = [];
  Position? _currentPosition;

  final List<String> _rubros = [
    'Suspensión',
    'Parte de motor',
    'Tren delantero',
    'Partes eléctricas',
    'Cauchos',
    'Accesorios',
  ];

  final List<String> _vehicleTypes = [
    'Carga Pesada',
    'Vehículos (Coches)',
    'Camioneta/Motos',
  ];

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // TODO: Show a user-friendly message
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // TODO: Show a user-friendly message
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // TODO: Show a user-friendly message and guide to settings
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    _currentPosition = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high, // This is the deprecated line
      // Correct way to use it with settings:
      // locationSettings: AndroidSettings(
      //   accuracy: LocationAccuracy.high,
      //   forceLocationManager: true,
      //   intervalDuration: const Duration(seconds: 10),
      //   //(Optional) set foreground notification config to keep the app alive
      //   //when going into the background
      //   foregroundNotificationConfig: const ForegroundNotificationConfig(
      //     notificationText:
      //         "Aplicación ejecutándose en segundo plano, recibiendo la ubicación",
      //     notificationTitle: "Ejecutando Ubirepuesto",
      //     enableWakeLock: true,
      //   )
      // ),
      // locationSettings: AppleSettings(
      //   accuracy: LocationAccuracy.high,
      //   activityType: ActivityType.fitness,
      //   distanceFilter: 100,
      //   pauseLocationUpdatesAutomatically: true,
      //   // Only set to true if our app will be started in the background.
      //   showBackgroundLocationIndicator: false,
      // ),
    );
    _addressController.text = 'Lat: ${_currentPosition!.latitude.toStringAsFixed(4)}, Lon: ${_currentPosition!.longitude.toStringAsFixed(4)}'; // Update address field with coordinates
    setState(() {}); // Update the UI to show location is obtained
  }

  void _registerStore() async {
    if (_formKey.currentState!.validate()) {
      String businessName = _businessNameController.text;
      String address = _addressController.text;
      String email = _emailController.text;
      String password = _passwordController.text;
      String phone = _phoneController.text;
      String brands = _brandsController.text;

      try {
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Save additional store details to Firestore
        await FirebaseFirestore.instance.collection('stores').doc(userCredential.user!.uid).set({
          'businessName': businessName,
          'address': address,
          'email': email,
          'phone': phone,
          'brands': brands,
          'selectedRubros': _selectedRubros,
          'selectedVehicleTypes': _selectedVehicleTypes,
          'latitude': _currentPosition?.latitude,
          'longitude': _currentPosition?.longitude,
          'role': 'store', // Assign a role
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro de tienda exitoso!')),
        );

        // Navigate to StoreDashboardScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const StoreDashboardScreen()),
        );
      } on FirebaseAuthException catch (e) {
        String message;
        if (e.code == 'weak-password') {
          message = 'La contraseña proporcionada es demasiado débil.';
        } else if (e.code == 'email-already-in-use') {
          message = 'La cuenta ya existe para ese correo electrónico.';
        } else {
          message = 'Error de registro: ${e.message}';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ocurrió un error inesperado: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _brandsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Registrar tienda'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Nombre de la tienda',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _businessNameController,
                decoration: InputDecoration(
                  hintText: 'Nombre de la tienda',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa el nombre de la tienda';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24.0),
              const Text(
                'Dirección',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  hintText: 'Dirección',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa la dirección';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton.icon(
                  onPressed: _getCurrentLocation,
                  icon: const Icon(Icons.location_on_outlined, color: Colors.black),
                  label: const Text(
                    'Obtener ubicación',
                    style: TextStyle(color: Colors.black),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 24.0),
              const Text(
                'Número de teléfono',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  hintText: 'Número de teléfono',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu número de teléfono';
                  }
                  return null;
                  },
              ),
              const SizedBox(height: 24.0),
              const Text(
                'Correo electrónico',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  hintText: 'Correo electrónico',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa tu correo electrónico';
                  }
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                    return 'Por favor ingresa un correo electrónico válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24.0),
              const Text(
                'Contraseña',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  hintText: 'Contraseña',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa una contraseña';
                  }
                  if (value.length < 6) {
                    return 'La contraseña debe tener al menos 6 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24.0),
              const Text(
                'Confirmar contraseña',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _confirmPasswordController,
                decoration: InputDecoration(
                  hintText: 'Confirmar contraseña',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor confirma tu contraseña';
                  }
                  if (value != _passwordController.text) {
                    return 'Las contraseñas no coinciden';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24.0),
              // Re-added Multi-select for Rubros with updated styling
              const Text(
                'Rubro(s) de Repuestos',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              MultiSelectDialogField(
                items: _rubros.map((rubro) => MultiSelectItem<String>(rubro, rubro)).toList(),
                title: const Text("Selecciona Rubro(s) de Repuestos"),
                selectedColor: Colors.blue,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                  // border: Border.all(color: Colors.blue, width: 1.8), // Removed border
                ),
                buttonIcon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                buttonText: Text(
                  "Selecciona Rubro(s)", // Updated button text for consistency
                  style: TextStyle(color: Colors.grey[700]), // Adjusted text color
                ),
                onConfirm: (values) {
                  setState(() {
                    _selectedRubros = values;
                  });
                },
                validator: (values) {
                  if (values == null || values.isEmpty) {
                    return "Por favor selecciona al menos un rubro.";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24.0),
              // Re-added Specialization buttons with updated styling
              const Text(
                'Especialización de Vehículos',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: _vehicleTypes.map((type) {
                  bool isSelected = _selectedVehicleTypes.contains(type);
                  return ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedVehicleTypes.add(type);
                        } else {
                          _selectedVehicleTypes.remove(type);
                        }
                      });
                    },
                    selectedColor: const Color(0xFFD3E0EA), // Light blue/grey for selected
                    labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.black), // Black text for both states
                    backgroundColor: Colors.grey[200], // Grey background for unselected
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10), // Rounded corners
                      side: BorderSide.none, // No border
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24.0),
              // Re-added Brands text field with updated styling
              const Text(
                'Marcas de vehículos (separadas por coma)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _brandsController,
                decoration: InputDecoration(
                  hintText: 'Ingresa las marcas',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                ),
              ),
              const SizedBox(height: 40.0),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _registerStore,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD3E0EA),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Registrarse',
                    style: TextStyle(fontSize: 18, color: Colors.black),
                  ),
                ),
              ),
              const SizedBox(height: 20.0),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
                child: const Center(
                  child: Text(
                    '¿Ya tiene una cuenta? Iniciar sesión',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
