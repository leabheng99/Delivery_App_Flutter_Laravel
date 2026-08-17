import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../../../core/theme/colors.dart';
import '../../../core/constants/app_constants.dart';

import '../categories/category_list_screen.dart';
import '../products/product_list_screen.dart';
import '../restaurants/restaurant_list_screen.dart';
import '../orders/order_list_screen.dart';
import '../deliveries/delivery_list_screen.dart';
import '../users/user_list_screen.dart';
import '../../authentication/login_screen.dart';
import '../../../core/services/auth_service.dart';
import '../../../providers/admin_providers.dart';
import '../products/manage_stock_screen.dart';
import '../reports/reports_screen.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final isStaff = AuthService.currentUser?['role'] == 'Staff';
    final userName = AuthService.currentUser?['name'] ?? (isStaff ? 'Staff' : 'Admin');
    
    int totalStock = 0;
    double inventoryValue = 0.0;
    
    if (productsAsync.hasValue) {
      final products = productsAsync.value!;
      for (var p in products) {
        totalStock += p.stockQty;
        final price = p.costPrice ?? p.sellingPrice ?? 0.0;
        inventoryValue += p.stockQty * price;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 180.0,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout, color: Colors.white, size: 20),
                ),
                onPressed: () async {
                  await AuthService.logout();
                  if (context.mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundLight,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Overview Section
                      Text(
                        'Overview',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              context,
                              title: 'Total Stock',
                              value: productsAsync.isLoading ? '...' : '$totalStock',
                              icon: Icons.inventory_2_rounded,
                              color: const Color(0xFF10B981), // Emerald
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              title: 'Inventory Value',
                              value: productsAsync.isLoading ? '...' : '\$${inventoryValue.toStringAsFixed(2)}',
                              icon: Icons.account_balance_wallet_rounded,
                              color: const Color(0xFFF59E0B), // Amber
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Management Section
                      Text(
                        'Management',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 16.0,
                        mainAxisSpacing: 16.0,
                        childAspectRatio: 1.1,
                        children: [
                          _buildGridCard(
                            context,
                            title: 'Categories',
                            icon: Icons.category_rounded,
                            color: const Color(0xFF3B82F6), // Blue
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryListScreen())),
                          ),
                          _buildGridCard(
                            context,
                            title: 'Products',
                            icon: Icons.fastfood_rounded,
                            color: const Color(0xFFF43F5E), // Rose
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductListScreen())),
                          ),
                          _buildGridCard(
                            context,
                            title: 'Restaurants',
                            icon: Icons.store_rounded,
                            color: const Color(0xFF8B5CF6), // Purple
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RestaurantListScreen())),
                          ),
                          if (isStaff) ...[
                            _buildGridCard(
                              context,
                              title: 'Orders',
                              icon: Icons.receipt_long_rounded,
                              color: const Color(0xFF0EA5E9), // Sky
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderListScreen())),
                            ),
                            _buildGridCard(
                              context,
                              title: 'Deliveries',
                              icon: Icons.local_shipping_rounded,
                              color: const Color(0xFF14B8A6), // Teal
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeliveryListScreen())),
                            ),
                          ],
                          _buildGridCard(
                            context,
                            title: 'Reports',
                            icon: Icons.analytics_rounded,
                            color: const Color(0xFF6366F1), // Indigo
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsScreen())),
                          ),
                          _buildGridCard(
                            context,
                            title: 'Manage Stock',
                            icon: Icons.inventory_2,
                            color: const Color(0xFFEC4899), // Pink
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageStockScreen())),
                          ),
                          if (!isStaff) ...[
                            _buildGridCard(
                              context,
                              title: 'Manage Staff',
                              icon: Icons.badge_rounded,
                              color: const Color(0xFF64748B), // Slate
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserListScreen(roleFilter: 'Staff'))),
                            ),
                            _buildGridCard(
                              context,
                              title: 'Manage Clients',
                              icon: Icons.group_rounded,
                              color: const Color(0xFFD97706), // Amber dark
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserListScreen(roleFilter: 'User'))),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 40), // Bottom padding
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, {required String title, required String value, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondaryLight,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimaryLight,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridCard(BuildContext context, {required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: color.withOpacity(0.1),
        highlightColor: color.withOpacity(0.05),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.divider.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimaryLight,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
