import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';

class VouchersScreen extends StatelessWidget {
  const VouchersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Vouchers')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        children: [
          _buildVoucherCard(context, '10% OFF', 'Valid for all orders above \$20', 'Expires in 3 days', true),
          const SizedBox(height: AppConstants.spacingM),
          _buildVoucherCard(context, 'FREE DELIVERY', 'Valid for your next 3 orders', 'Expires in 7 days', false),
          const SizedBox(height: AppConstants.spacingM),
          _buildVoucherCard(context, '\$5 OFF', 'Valid for new users only', 'Expired', false, isExpired: true),
        ],
      ),
    );
  }

  Widget _buildVoucherCard(BuildContext context, String title, String desc, String expiry, bool isSpecial, {bool isExpired = false}) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: isSpecial ? Border.all(color: AppColors.primary, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isExpired ? Colors.grey.withOpacity(0.2) : AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.local_offer, color: isExpired ? Colors.grey : AppColors.primary, size: 30),
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title, 
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 18,
                    color: isExpired ? Colors.grey : null,
                    decoration: isExpired ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(desc, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(expiry, style: TextStyle(color: isExpired ? Colors.red : Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
