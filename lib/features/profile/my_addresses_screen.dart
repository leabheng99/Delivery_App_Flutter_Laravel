import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/services/language_service.dart';
import '../../core/services/location_service.dart';
import '../../models/selected_location.dart';
import '../../widgets/buttons/custom_button.dart';
import '../checkout/map_selection_screen.dart';

class MyAddressesScreen extends StatefulWidget {
  const MyAddressesScreen({super.key});

  @override
  State<MyAddressesScreen> createState() => _MyAddressesScreenState();
}

class _MyAddressesScreenState extends State<MyAddressesScreen> {
  SelectedLocation? _savedLocation;

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final saved = await LocationService.loadSavedLocation();
    if (mounted) setState(() => _savedLocation = saved);
  }

  Future<void> _addOrChangeAddress() async {
    final result = await Navigator.push<SelectedLocation>(
      context,
      MaterialPageRoute(
        builder: (context) => MapSelectionScreen(initialLocation: _savedLocation),
      ),
    );
    if (result != null && mounted) {
      setState(() => _savedLocation = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LanguageService.t('my_addresses'))),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        children: [
          if (_savedLocation != null)
            _buildAddressCard(
              context,
              LanguageService.t('home_address'),
              _savedLocation!.address,
              true,
            )
          else
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingXl),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppConstants.radiusL),
              ),
              child: Column(
                children: [
                  const Icon(Icons.location_off_outlined, size: 48, color: AppColors.primary),
                  const SizedBox(height: AppConstants.spacingM),
                  Text(
                    LanguageService.t('tap_to_select_address'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppConstants.spacingXxl),
          CustomButton(
            text: _savedLocation == null
                ? LanguageService.t('add_address')
                : LanguageService.t('change'),
            icon: Icons.add_location_alt_outlined,
            onPressed: _addOrChangeAddress,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context, String title, String address, bool isDefault) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        border: isDefault ? Border.all(color: AppColors.primary, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.location_on_rounded, color: AppColors.primary),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    if (isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          LanguageService.t('default_label'),
                          style: const TextStyle(color: AppColors.primary, fontSize: 10),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(address, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: _addOrChangeAddress,
          ),
        ],
      ),
    );
  }
}
