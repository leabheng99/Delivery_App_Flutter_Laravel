import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/admin_providers.dart';
import '../../../core/constants/app_constants.dart';

class OrderListScreen extends ConsumerWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(adminOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Orders'),
      ),
      body: ordersAsync.when(
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('No orders found.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final user = order['user'];
              return Card(
                margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusM)),
                child: ExpansionTile(
                  title: Text('Order #${order['id']} - ${order['status'].toString().toUpperCase()}'),
                  subtitle: Text('User: ${user['name']} | Total: \$${order['total_amount']}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppConstants.spacingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Delivery Address: ${order['delivery_address']}', style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: AppConstants.spacingS),
                          Text('Payment Method: ${order['payment_method']}', style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: AppConstants.spacingM),
                          const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: AppConstants.spacingS),
                          ...List.generate(
                            (order['items'] as List).length,
                            (i) {
                              final item = order['items'][i];
                              final food = item['food'];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('${item['quantity']}x ${food['name'] ?? 'Unknown'}'),
                                    Text('\$${item['price']}'),
                                  ],
                                ),
                              );
                            },
                          )
                        ],
                      ),
                    )
                  ],
                ),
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
