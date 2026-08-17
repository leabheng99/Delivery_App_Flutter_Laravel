import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/admin_providers.dart';
import '../../../models/product.dart';
import '../../../core/theme/colors.dart';

class ManageStockScreen extends ConsumerWidget {
  const ManageStockScreen({super.key});

  String _getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;
    final host = 'http://127.0.0.1:8000'; // Fallback
    return '$host/storage/$imagePath';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Stock'),
      ),
      body: productsAsync.when(
        data: (products) {
          if (products.isEmpty) {
            return const Center(child: Text('No products found.'));
          }
          return ListView.builder(
            itemCount: products.length,
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            itemBuilder: (context, index) {
              final product = products[index];
              return _StockListItem(
                product: product,
                getImageUrl: _getImageUrl,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _StockListItem extends ConsumerStatefulWidget {
  final Product product;
  final String Function(String?) getImageUrl;

  const _StockListItem({required this.product, required this.getImageUrl});

  @override
  ConsumerState<_StockListItem> createState() => _StockListItemState();
}

class _StockListItemState extends ConsumerState<_StockListItem> {
  late int _currentStock;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentStock = widget.product.stockQty;
  }
  
  @override
  void didUpdateWidget(covariant _StockListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.product.stockQty != oldWidget.product.stockQty && !_isUpdating) {
      _currentStock = widget.product.stockQty;
    }
  }

  Future<void> _updateStock(int newStock) async {
    if (newStock < 0) return;
    setState(() => _isUpdating = true);
    
    try {
      final repo = ref.read(adminProductRepositoryProvider);
      
      await repo.recordStockMovement(widget.product.id, newStock, 'ADJUST');
      
      if (mounted) {
        setState(() {
          _currentStock = newStock;
        });
        // We shouldn't invalidate the provider immediately if it causes rebuilds that interrupt editing, 
        // but it's safe since the user tapped a button.
        ref.invalidate(productsProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating stock: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: (widget.product.image != null && widget.product.image!.isNotEmpty)
                  ? Image.network(
                      widget.getImageUrl(widget.product.image),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 60, height: 60, color: Colors.grey[200],
                        child: const Icon(Icons.image_not_supported, color: Colors.grey),
                      ),
                    )
                  : Container(
                      width: 60, height: 60, color: Colors.grey[200],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.productName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Price: \$${widget.product.sellingPrice}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: AppColors.error),
                  onPressed: _isUpdating || _currentStock <= 0 ? null : () => _updateStock(_currentStock - 1),
                ),
                SizedBox(
                  width: 32,
                  child: _isUpdating 
                      ? const Center(child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)))
                      : Text(
                          '$_currentStock',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                  onPressed: _isUpdating ? null : () => _updateStock(_currentStock + 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
