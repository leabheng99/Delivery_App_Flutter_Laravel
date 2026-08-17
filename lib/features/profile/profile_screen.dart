import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../core/services/language_service.dart';
import 'edit_profile_screen.dart';
import 'my_addresses_screen.dart';
import 'my_orders_screen.dart';
import 'payment_methods_screen.dart';
import 'vouchers_screen.dart';
import 'notifications_screen.dart';
import '../settings/settings_screen.dart';
import '../authentication/login_screen.dart';
import '../../core/services/auth_service.dart';
import '../admin/products/manage_stock_screen.dart';
import '../admin/reports/reports_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: LanguageService.notifier,
      builder: (context, lang, _) {
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildHeader(context),
                  const SizedBox(height: AppConstants.spacingL),
                  if (AuthService.currentUser?['role'] == 'Admin' || AuthService.currentUser?['role'] == 'Staff') ...[
                    _buildProfileOption(context, Icons.inventory_2_outlined, 'Manage Stock', () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageStockScreen()));
                    }),
                    _buildProfileOption(context, Icons.analytics_outlined, 'Reports', () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const ReportsScreen()));
                    }),
                  ],
                  _buildProfileOption(context, Icons.person_outline_rounded, LanguageService.t('edit_profile'), () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfileScreen()));
                    setState(() {});
                  }),
                  _buildProfileOption(context, Icons.location_on_outlined, LanguageService.t('my_addresses'), () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const MyAddressesScreen()));
                  }),
                  _buildProfileOption(context, Icons.receipt_long_outlined, LanguageService.t('my_orders'), () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const MyOrdersScreen()));
                  }),
                  _buildProfileOption(context, Icons.account_balance_wallet_outlined, LanguageService.t('payment_methods'), () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentMethodsScreen()));
                  }),
                  _buildProfileOption(context, Icons.local_offer_outlined, LanguageService.t('vouchers'), () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const VouchersScreen()));
                  }),
                  _buildProfileOption(context, Icons.notifications_outlined, LanguageService.t('notifications'), () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
                  }),
                  const SizedBox(height: AppConstants.spacingM),
                  _buildProfileOption(context, Icons.settings_outlined, LanguageService.t('settings'), () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                  }),
                  const SizedBox(height: AppConstants.spacingL),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXl),
                    child: _buildLogoutButton(context),
                  ),
                  const SizedBox(height: AppConstants.spacingXxl),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacingXl,
        AppConstants.spacingL,
        AppConstants.spacingXl,
        AppConstants.spacingXxl,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppConstants.radiusXl)),
        image: const DecorationImage(
          image: AssetImage('assets/images/Food_Logo.png'),
          fit: BoxFit.cover,
          opacity: 0.15,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity( 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                LanguageService.t('profile_title'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.white),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                },
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity( 0.15), blurRadius: 12),
              ],
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundImage: (AuthService.currentUser?['avatar'] != null &&
                      AuthService.currentUser!['avatar'].toString().isNotEmpty)
                  ? NetworkImage(AuthService.currentUser!['avatar'])
                  : const AssetImage('assets/images/emptyuser.png') as ImageProvider,
            ),
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            AuthService.currentUser?['name'] ?? LanguageService.t('guest_user'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AuthService.currentUser?['email'] ?? LanguageService.t('no_email'),
            style: TextStyle(
              color: Colors.white.withOpacity( 0.85),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXl, vertical: 4),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingM, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.radiusM),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondaryLight),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Material(
      color: AppColors.error.withOpacity( 0.08),
      borderRadius: BorderRadius.circular(AppConstants.radiusM),
      child: InkWell(
        onTap: () {
          AuthService.currentUser = null;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        },
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
            border: Border.all(color: AppColors.error.withOpacity( 0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
              const SizedBox(width: 8),
              Text(
                LanguageService.t('logout'),
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
