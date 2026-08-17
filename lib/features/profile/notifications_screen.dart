import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        children: [
          _buildNotificationCard(context, 'Order Arrived! 🍔', 'Your order #123 has arrived. Enjoy your meal!', 'Just now', true),
          const Divider(),
          _buildNotificationCard(context, 'Promo Code', 'Use code WELCOME10 for 10% off your next order.', '2 hours ago', false),
          const Divider(),
          _buildNotificationCard(context, 'Order Placed', 'Your order #123 has been confirmed.', '45 mins ago', false),
          const Divider(),
          _buildNotificationCard(context, 'New Restaurant', 'Sushi master is now available in your area!', 'Yesterday', false),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, String title, String desc, String time, bool isUnread) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingM),
      color: isUnread ? AppColors.primary.withOpacity(0.05) : Colors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isUnread ? AppColors.primary.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.notifications_active, color: isUnread ? AppColors.primary : Colors.grey, size: 20),
          ),
          const SizedBox(width: AppConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: isUnread ? FontWeight.bold : FontWeight.normal, fontSize: 16)),
                const SizedBox(height: 4),
                Text(desc, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(time, style: TextStyle(color: isUnread ? AppColors.primary : Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
