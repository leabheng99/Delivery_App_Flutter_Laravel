import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../widgets/buttons/custom_button.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Methods')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        children: [
          _buildPaymentCard(context, 'ACLEDA Bank', '**** **** **** 1234', true, 'https://play-lh.googleusercontent.com/wP01Zl-a7D7P892t-t30nQ0mO4QyDty6H-X4D35h3a_v3kH2gB8E3eG5xJq-6Z0s1A'),
          const SizedBox(height: AppConstants.spacingM),
          _buildPaymentCard(context, 'Visa Card', '**** **** **** 9876', false, 'https://upload.wikimedia.org/wikipedia/commons/4/41/Visa_Logo.png'),
          const SizedBox(height: AppConstants.spacingXxl),
          CustomButton(
            text: 'Add New Payment Method',
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(BuildContext context, String title, String subtitle, bool isDefault, String imageUrl) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: isDefault ? Border.all(color: AppColors.primary, width: 2) : null,
      ),
      child: Row(
        children: [
          Image.network(imageUrl, width: 40, height: 40, errorBuilder: (c,e,s) => const Icon(Icons.credit_card, size: 40)),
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
                        child: const Text('Default', style: TextStyle(color: AppColors.primary, fontSize: 10)),
                      ),
                    ]
                  ],
                ),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () {},
          )
        ],
      ),
    );
  }
}
