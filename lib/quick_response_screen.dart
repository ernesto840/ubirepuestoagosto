import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuickResponseScreen extends StatefulWidget {
  final String requestId;
  final String partName;
  final String carMake;
  final String carModel;
  final String carYear;

  const QuickResponseScreen({
    super.key,
    required this.requestId,
    required this.partName,
    required this.carMake,
    required this.carModel,
    required this.carYear,
  });

  @override
  State<QuickResponseScreen> createState() => _QuickResponseScreenState();
}

class _QuickResponseScreenState extends State<QuickResponseScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _availabilityController = TextEditingController();
  final TextEditingController _deliveryTimeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _priceController.dispose();
    _availabilityController.dispose();
    _deliveryTimeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _sendQuote() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Usuario no autenticado.')),
        );
      }
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('partRequests')
          .doc(widget.requestId)
          .collection('offers')
          .add({
        'storeId': user.uid,
        'requestId': widget.requestId,
        'partName': widget.partName,
        'carMake': widget.carMake,
        'carModel': widget.carModel,
        'carYear': widget.carYear,
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'availability': _availabilityController.text.trim(),
        'deliveryTime': _deliveryTimeController.text.trim(),
        'description': _descriptionController.text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'offered',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Oferta enviada con éxito!')),
        );
        Navigator.of(context).pop(); // Go back to the previous screen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar oferta: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Responder Solicitud'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Solicitud para: ${widget.partName}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'Vehículo: ${widget.carMake} ${widget.carModel} (${widget.carYear})',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Precio de la oferta', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa un precio.';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Por favor ingresa un número válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _availabilityController,
                decoration: const InputDecoration(labelText: 'Disponibilidad (Ej: Inmediata, 2-3 días)', border: OutlineInputBorder()),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa la disponibilidad.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deliveryTimeController,
                decoration: const InputDecoration(labelText: 'Tiempo de entrega (Ej: 1 hora, 1 día)', border: OutlineInputBorder()),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingresa el tiempo de entrega.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Comentarios adicionales (opcional)', border: OutlineInputBorder()),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _sendQuote,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                ),
                child: const Text('Enviar Oferta', style: TextStyle(fontSize: 18.0)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
