import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/services/language_service.dart';
import '../../core/services/location_service.dart';
import '../../models/selected_location.dart';
import '../../widgets/buttons/custom_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/cart_provider.dart';
import 'order_success_screen.dart';
import 'map_selection_screen.dart';
import '../../core/services/order_service.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  SelectedLocation? _deliveryLocation;
  bool _isLoadingAddress = true;
  bool _isPaid = false;
  bool _isCheckingPayment = false;
  bool _isSubmitting = false;
  bool _isStockVerified = false;
  bool _isValidatingStock = false;

  @override
  void initState() {
    super.initState();
    _loadDeliveryAddress();
  }

  Future<void> _loadDeliveryAddress() async {
    setState(() => _isLoadingAddress = true);

    var saved = await LocationService.loadSavedLocation();
    saved ??= await LocationService.getCurrentLocation();

    if (saved != null && LocationService.isWithinPhnomPenh(saved.latitude, saved.longitude)) {
      await LocationService.saveLocation(saved);
    } else {
      saved = null;
    }

    if (mounted) {
      setState(() {
        _deliveryLocation = saved;
        _isLoadingAddress = false;
      });
    }
  }

  Future<void> _openMapPicker() async {
    final result = await Navigator.push<SelectedLocation>(
      context,
      MaterialPageRoute(
        builder: (context) => MapSelectionScreen(initialLocation: _deliveryLocation),
      ),
    );

    if (result != null && mounted) {
      setState(() => _deliveryLocation = result);
    }
  }

  Future<void> _verifyPayment() async {
    setState(() => _isCheckingPayment = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isCheckingPayment = false;
        _isPaid = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LanguageService.t('payment_success')),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _verifyStock() async {
    setState(() => _isValidatingStock = true);
    
    final cartState = ref.read(cartProvider);
    final List<Map<String, dynamic>> items = cartState.items
        .map<Map<String, dynamic>>((item) => {
              'id': item.food.id,
              'quantity': item.quantity,
              'price': item.food.price,
            })
        .toList();

    final result = await OrderService.validateStock(items: items);

    if (!mounted) return;
    setState(() => _isValidatingStock = false);

    if (result['success'] == true) {
      setState(() => _isStockVerified = true);
    } else {
      _showErrorDialog(result['message'] ?? LanguageService.t('error'));
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.error),
            const SizedBox(width: 8),
            Expanded(child: Text(LanguageService.t('order_failed'))),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusL)),
      ),
    );
  }

  String get _addressDisplay {
    if (_isLoadingAddress) return LanguageService.t('loading');
    if (_deliveryLocation == null) return LanguageService.t('tap_to_select_address');
    return _deliveryLocation!.address;
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(LanguageService.t('checkout_title')),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppConstants.spacingXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LanguageService.t('delivery_address'),
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppConstants.spacingM),
              Material(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
                child: InkWell(
                  onTap: _openMapPicker,
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  child: Container(
                    padding: const EdgeInsets.all(AppConstants.spacingM),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppConstants.radiusL),
                      border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.location_on_rounded, color: AppColors.primary),
                        ),
                        const SizedBox(width: AppConstants.spacingM),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                LanguageService.t('home_address'),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              _isLoadingAddress
                                  ? Row(
                                      children: [
                                        const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(_addressDisplay, style: Theme.of(context).textTheme.bodySmall),
                                      ],
                                    )
                                  : Text(
                                      _addressDisplay,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _openMapPicker,
                          child: Text(LanguageService.t('change')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXxl),
              Text(
                LanguageService.t('payment_method'),
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppConstants.spacingM),
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.qr_code_rounded, color: AppColors.primary),
                        const SizedBox(width: AppConstants.spacingM),
                        Expanded(
                          child: Text(
                            LanguageService.t('scan_to_pay'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingL),
                    if (!_isStockVerified)
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: _isValidatingStock ? null : _verifyStock,
                          icon: _isValidatingStock 
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                              : const Icon(Icons.arrow_forward_rounded),
                          label: Text(_isValidatingStock ? LanguageService.t('loading') : LanguageService.t('proceed_to_payment')),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      )
                    else if (_isPaid)
                      Column(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 60),
                          const SizedBox(height: AppConstants.spacingS),
                          Text(
                            LanguageService.t('payment_verified'),
                            style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                        ],
                      )
                    else ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppConstants.radiusM),
                        child: Image.asset(
                          'assets/images/qr_payment.jpg',
                          height: 200,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingM),
                      _isCheckingPayment
                          ? const CircularProgressIndicator(color: AppColors.primary)
                          : TextButton.icon(
                              onPressed: _verifyPayment,
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(LanguageService.t('verify_payment')),
                              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                            ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingXxl),
              Text(
                LanguageService.t('order_summary'),
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppConstants.spacingM),
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    _priceRow(LanguageService.t('subtotal'), cartState.subtotal),
                    const SizedBox(height: AppConstants.spacingS),
                    _priceRow(LanguageService.t('delivery_fee'), cartState.deliveryFee),
                    const Divider(height: AppConstants.spacingXl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(LanguageService.t('total'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                        Text(
                          '\$${cartState.total.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: SafeArea(
          top: false,
          child: CustomButton(
            text: _isSubmitting ? LanguageService.t('placing_order') : LanguageService.t('place_order'),
            onPressed: _handlePlaceOrder,
          ),
        ),
      ),
    );
  }

  Widget _priceRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text('\$${amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  void _handlePlaceOrder() {
    if (_deliveryLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LanguageService.t('select_address_first')),
          backgroundColor: AppColors.error,
        ),
      );
      _openMapPicker();
      return;
    }

    if (!_isPaid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LanguageService.t('complete_payment_first')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    _submitOrder();
  }

  Future<void> _submitOrder() async {
    if (_isSubmitting || _deliveryLocation == null) return;

    setState(() => _isSubmitting = true);

    final cartState = ref.read(cartProvider);
    final List<Map<String, dynamic>> items = cartState.items
        .map<Map<String, dynamic>>((item) => {
              'id': item.food.id,
              'quantity': item.quantity,
              'price': item.food.price,
            })
        .toList();

    final result = await OrderService.placeOrder(
      totalAmount: cartState.total,
      deliveryAddress: _deliveryLocation!.address,
      paymentMethod: 'qr_acleda',
      items: items,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result['success']) {
      ref.read(cartProvider.notifier).clearCart();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OrderSuccessScreen()),
      );
    } else {
      _showErrorDialog(result['message'] ?? LanguageService.t('order_failed'));
    }
  }
}
