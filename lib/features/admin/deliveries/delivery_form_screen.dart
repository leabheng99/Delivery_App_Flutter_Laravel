import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/delivery.dart';
import '../../../providers/admin_providers.dart';

class DeliveryFormScreen extends ConsumerStatefulWidget {
  final Delivery? delivery;

  const DeliveryFormScreen({super.key, this.delivery});

  @override
  ConsumerState<DeliveryFormScreen> createState() => _DeliveryFormScreenState();
}

class _DeliveryFormScreenState extends ConsumerState<DeliveryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  String? _phone;
  String? _vehicleType;
  late String _status;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _name = widget.delivery?.name ?? '';
    _phone = widget.delivery?.phone;
    _vehicleType = widget.delivery?.vehicleType;
    _status = widget.delivery?.status ?? 'Available';
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    try {
      final newDelivery = Delivery(
        id: widget.delivery?.id ?? 0,
        name: _name,
        phone: _phone,
        vehicleType: _vehicleType,
        status: _status,
      );

      if (widget.delivery == null) {
        await ref.read(adminDeliveryRepositoryProvider).createDelivery(newDelivery);
      } else {
        await ref.read(adminDeliveryRepositoryProvider).updateDelivery(newDelivery.id, newDelivery);
      }

      ref.invalidate(deliveriesProvider);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved successfully!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.delivery == null ? 'Add Delivery Person' : 'Edit Delivery Person'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      initialValue: _name,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (value) => value!.isEmpty ? 'Please enter name' : null,
                      onSaved: (value) => _name = value!,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: _phone,
                      decoration: const InputDecoration(labelText: 'Phone'),
                      onSaved: (value) => _phone = value,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: _vehicleType,
                      decoration: const InputDecoration(labelText: 'Vehicle Type (e.g. Moto)'),
                      onSaved: (value) => _vehicleType = value,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: ['Available', 'Busy', 'Offline'].map((s) {
                        return DropdownMenuItem(value: s, child: Text(s));
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _status = val!;
                        });
                      },
                      onSaved: (value) => _status = value!,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
