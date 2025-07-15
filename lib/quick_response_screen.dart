import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  void _sendQuote() async {
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Usuario no autenticado.')),
      );
      return;
    }

    if (_priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa el precio.')),
      );
      return;
    }

    try {
      // Fetch the original request to get the clientId
      DocumentSnapshot requestDoc = await FirebaseFirestore.instance.collection('requests').doc(widget.requestId).get();

      if (!requestDoc.exists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: Solicitud original no encontrada.')),
          );
        }
        return;
      }

      String clientId = requestDoc.get('clientId');

      await FirebaseFirestore.instance.collection('quotes').add({
        'requestId': widget.requestId,
        'clientId': clientId, // Save the clientId from the original request
        'partName': widget.partName,
        'carMake': widget.carMake,
        'carModel': widget.carModel,
        'carYear': widget.carYear,
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'availability': _availabilityController.text.trim(),
        'deliveryTime': _deliveryTimeController.text.trim(),
        'description': _descriptionController.text.trim(),
        'storeId': user.uid,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cotización enviada exitosamente!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar cotización: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Responder Cotización'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              'Solicitud de Repuesto: ${widget.partName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text('Vehículo: ${widget.carMake} ${widget.carModel} (${widget.carYear})'),
            const SizedBox(height: 20),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Precio de la cotización',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _availabilityController,
              decoration: const InputDecoration(
                labelText: 'Disponibilidad (ej. En stock, Bajo pedido)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _deliveryTimeController,
              decoration: const InputDecoration(
                labelText: 'Tiempo de entrega (ej. 2-3 días, Inmediata)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción Opcional',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _sendQuote,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('Enviar Cotización'),
            ),
          ],
        ),
      ),
    );
  }
}