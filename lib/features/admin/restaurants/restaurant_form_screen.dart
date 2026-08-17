import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/restaurant_model.dart';
import '../../../providers/admin_providers.dart';

class RestaurantFormScreen extends ConsumerStatefulWidget {
  final Restaurant? restaurant;

  const RestaurantFormScreen({super.key, this.restaurant});

  @override
  ConsumerState<RestaurantFormScreen> createState() => _RestaurantFormScreenState();
}

class _RestaurantFormScreenState extends ConsumerState<RestaurantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _imageUrlController;
  late TextEditingController _ratingController;
  late TextEditingController _deliveryTimeController;
  late TextEditingController _distanceController;
  late TextEditingController _deliveryFeeController;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.restaurant?.name ?? '');
    _imageUrlController = TextEditingController(text: widget.restaurant?.imageUrl ?? '');
    _ratingController = TextEditingController(text: widget.restaurant?.rating.toString() ?? '0.0');
    _deliveryTimeController = TextEditingController(text: widget.restaurant?.deliveryTime ?? '');
    _distanceController = TextEditingController(text: widget.restaurant?.distance.toString() ?? '0.0');
    _deliveryFeeController = TextEditingController(text: widget.restaurant?.deliveryFee.toString() ?? '0.0');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageUrlController.dispose();
    _ratingController.dispose();
    _deliveryTimeController.dispose();
    _distanceController.dispose();
    _deliveryFeeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      try {
        final data = {
          'name': _nameController.text,
          'imageUrl': _imageUrlController.text,
          'rating': double.tryParse(_ratingController.text) ?? 0.0,
          'deliveryTime': _deliveryTimeController.text,
          'distance': double.tryParse(_distanceController.text) ?? 0.0,
          'deliveryFee': double.tryParse(_deliveryFeeController.text) ?? 0.0,
          'categories': [], // default empty for now
        };

        if (_selectedImage == null && _imageUrlController.text.trim().isNotEmpty) {
          data['imageUrl'] = _imageUrlController.text.trim();
        }

        if (widget.restaurant == null) {
          await ref.read(adminRestaurantRepositoryProvider).createRestaurant(data, _selectedImage);
        } else {
          await ref.read(adminRestaurantRepositoryProvider).updateRestaurant(widget.restaurant!.id, data, _selectedImage);
        }
        ref.invalidate(restaurantsProvider);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved successfully')));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.restaurant != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Restaurant' : 'Add Restaurant')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Restaurant Name'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey),
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!, fit: BoxFit.cover),
                      )
                    : _imageUrlController.text.trim().isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              _imageUrlController.text.trim(),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                            ),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Tap to pick image'),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(labelText: 'Or enter Image URL'),
              onChanged: (value) => setState(() {}),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ratingController,
              decoration: const InputDecoration(labelText: 'Rating (0-5)'),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deliveryTimeController,
              decoration: const InputDecoration(labelText: 'Delivery Time (e.g. 15-20 min)'),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _distanceController,
              decoration: const InputDecoration(labelText: 'Distance (km)'),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deliveryFeeController,
              decoration: const InputDecoration(labelText: 'Delivery Fee (\$)'),
              keyboardType: TextInputType.number,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Save Restaurant'),
            ),
          ],
        ),
      ),
    );
  }
}
