import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/product.dart';
import '../../../providers/admin_providers.dart';
import 'package:flutter/services.dart';

class ProductFormScreen extends ConsumerStatefulWidget {
  final Product? product; // null for Add, not null for Edit

  const ProductFormScreen({super.key, this.product});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _codeController;
  late TextEditingController _descController;
  late TextEditingController _sellPriceController;
  late TextEditingController _costPriceController;
  late TextEditingController _stockController;
  late TextEditingController _barcodeController;
  late TextEditingController _imageUrlController;
  
  String _status = 'Active';
  int? _selectedCategoryId;
  File? _selectedImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.productName ?? '');
    _codeController = TextEditingController(text: widget.product?.productCode ?? '');
    _descController = TextEditingController(text: widget.product?.description ?? '');
    _sellPriceController = TextEditingController(text: widget.product?.sellingPrice?.toString() ?? '');
    _costPriceController = TextEditingController(text: widget.product?.costPrice?.toString() ?? '');
    _stockController = TextEditingController(text: widget.product?.stockQty.toString() ?? '');
    _barcodeController = TextEditingController(text: widget.product?.barcode ?? '');
    _imageUrlController = TextEditingController(text: widget.product?.image?.startsWith('http') == true ? widget.product?.image : '');
    _status = widget.product?.status ?? 'Active';
    _selectedCategoryId = widget.product?.categoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descController.dispose();
    _sellPriceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _barcodeController.dispose();
    _imageUrlController.dispose();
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    setState(() => _isLoading = true);

    final Map<String, dynamic> data = {
      'category_id': _selectedCategoryId,
      'product_code': _codeController.text.trim(),
      'product_name': _nameController.text.trim(),
      'description': _descController.text.trim(),
      'cost_price': _costPriceController.text.trim(),
      'selling_price': _sellPriceController.text.trim(),
      'stock_qty': _stockController.text.trim(),
      'barcode': _barcodeController.text.trim(),
      'status': _status,
    };

    if (_selectedImage == null && _imageUrlController.text.trim().isNotEmpty) {
      data['image'] = _imageUrlController.text.trim();
    }

    try {
      final repo = ref.read(adminProductRepositoryProvider);
      if (widget.product == null) {
        await repo.createProduct(data, _selectedImage);
      } else {
        await repo.updateProduct(widget.product!.id, data, _selectedImage);
      }
      
      ref.invalidate(productsProvider);
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Success!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;
    // Assuming ApiService.baseUrl is something like http://192.168.x.x:8000/api
    // Images are usually at http://192.168.x.x:8000/storage/...
    final host = 'http://127.0.0.1:8000'; // Fallback
    return '$host/storage/$imagePath';
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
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
                            ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(_selectedImage!, fit: BoxFit.cover))
                            : (_imageUrlController.text.trim().isNotEmpty)
                                ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(_getImageUrl(_imageUrlController.text.trim()), fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.image_not_supported)))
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
                      decoration: const InputDecoration(labelText: 'Or enter Image URL', border: OutlineInputBorder()),
                      onChanged: (value) {
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),
                    categoriesAsync.when(
                      data: (categories) {
                        // Ensure selected id exists in the fetched list
                        if (_selectedCategoryId != null && !categories.any((c) => c.id == _selectedCategoryId)) {
                          _selectedCategoryId = null; // Reset if invalid
                        }
                        
                        return DropdownButtonFormField<int>(
                          value: _selectedCategoryId,
                          decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                          items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.categoryName))).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedCategoryId = val);
                          },
                          validator: (val) => val == null ? 'Please select category' : null,
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (e, s) => Text('Error loading categories: $e'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
                      validator: (val) => val!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _codeController,
                      decoration: const InputDecoration(labelText: 'Product Code', border: OutlineInputBorder()),
                      validator: (val) => val!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _sellPriceController,
                      decoration: const InputDecoration(labelText: 'Selling Price', border: OutlineInputBorder()),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        final numValue = double.tryParse(val);
                        if (numValue == null) {
                          return 'Please enter a valid number';
                        }
                        if (numValue < 0) {
                          return 'Negative price is not allowed';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _costPriceController,
                      decoration: const InputDecoration(labelText: 'Cost Price', border: OutlineInputBorder()),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      validator: (val) {
                        if (val != null && val.isNotEmpty) {
                          final numValue = double.tryParse(val);
                          if (numValue == null) {
                            return 'Please enter a valid number';
                          }
                          if (numValue < 0) {
                            return 'Negative price is not allowed';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _stockController,
                      decoration: const InputDecoration(labelText: 'Stock Quantity', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (val) {
                        if (val != null && val.isNotEmpty) {
                          final numValue = int.tryParse(val);
                          if (numValue == null) {
                            return 'Please enter a valid number';
                          }
                          if (numValue < 0) {
                            return 'Negative quantity is not allowed';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _barcodeController,
                      decoration: const InputDecoration(labelText: 'Barcode', border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descController,
                      decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _status,
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                      items: ['Active', 'Inactive'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _status = val);
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: Text(widget.product == null ? 'Create' : 'Update'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
