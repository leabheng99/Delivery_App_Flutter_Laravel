import 'package:flutter/material.dart';

/// Simple language service — toggles between Khmer ('km') and English ('en').
/// UI widgets listen via [LanguageService.notifier].
class LanguageService {
  LanguageService._();

  /// Reactive notifier — listen to rebuild UI when language changes.
  static final ValueNotifier<String> notifier = ValueNotifier<String>('en');

  static String get currentLanguage => notifier.value;
  static bool get isKhmer => notifier.value == 'km';

  static void toggle() {
    notifier.value = isKhmer ? 'en' : 'km';
  }

  static void setLanguage(String lang) {
    notifier.value = lang;
  }

  /// Translate a key to the current language.
  static String t(String key) {
    return _translations[currentLanguage]?[key] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'en': {
      // Nav
      'home': 'Home',
      'favorites': 'Favorite',
      'cart': 'Cart',
      'profile': 'Profile',
      // Home
      'delivering_to': 'Delivering to',
      'address': '123 Main Street',
      'categories': 'Categories',
      'popular_restaurants': 'Popular Restaurants',
      'recommended_foods': 'Recommended Foods',
      'see_all': 'See All',
      'special_offer': 'Special Offer',
      'offer_desc': 'Get 50% off your first order!',
      'search_hint': 'Search for food or restaurants...',
      'greeting': 'Hello,',
      'order_now': 'Order Now',
      'coming_soon': 'Coming soon',
      'subtotal': 'Subtotal',
      'delivery_fee': 'Delivery Fee',
      'proceed_checkout': 'Proceed to Checkout',
      // Location
      'select_location': 'Select Location',
      'confirm_location': 'Confirm Location',
      'selected_address': 'Selected Address',
      'tap_to_select_address': 'Tap to select delivery address',
      'drag_map_hint': 'Drag the map to select your location',
      'location_permission_denied': 'Location permission denied. Please enable GPS.',
      'delivery_pnom_penh_only': 'Delivery available in Phnom Penh, Cambodia only',
      'location_outside_pnom_penh': 'Please select a location within Phnom Penh',
      'location_must_be_cambodia': 'Delivery address must be in Cambodia',
      'location_must_be_pnom_penh': 'Delivery address must be in Phnom Penh city',
      'location_outside_or_denied': 'GPS is unavailable or you are outside Phnom Penh. Please select on the map.',
      'select_address_first': 'Please select a delivery address first',
      // Checkout
      'checkout_title': 'Checkout',
      'delivery_address': 'Delivery Address',
      'payment_method': 'Payment Method',
      'scan_to_pay': 'Scan to Pay (ACLEDA)',
      'verify_payment': 'I have paid. Verify now.',
      'payment_success': 'Payment Successful!',
      'payment_verified': 'Payment Verified',
      'order_summary': 'Order Summary',
      'place_order': 'Place Order',
      'placing_order': 'Placing Order...',
      'complete_payment_first': 'Please complete the QR payment and verify it first.',
      'order_failed': 'Failed to place order.',
      'home_address': 'Home',
      'change': 'Change',
      'add_address': 'Add New Address',
      'default_label': 'Default',
      // Login
      'welcome_text': 'Welcome to Food Delivery',
      'login_subtitle': 'Login to continue using Food Delivery',
      'email': 'Email Address',
      'password': 'Password',
      'forgot_password': 'Forgot Password?',
      'login': 'Login',
      'cancel': 'Cancel',
      'no_account': "Don't have an account?",
      'register': 'Register',
      // Profile
      'profile_title': 'Profile',
      'edit_profile': 'Edit Profile',
      'my_addresses': 'My Addresses',
      'my_orders': 'My Orders',
      'payment_methods': 'Payment Methods',
      'vouchers': 'Vouchers',
      'notifications': 'Notifications',
      'logout': 'Logout',
      'guest_user': 'Guest User',
      'no_email': 'No email address',
      // Cart
      'cart_title': 'My Cart',
      'cart_empty': 'Your cart is empty',
      'cart_empty_sub': 'Add some food to your cart',
      'checkout': 'Checkout',
      'total': 'Total',
      'remove': 'Remove',
      // Search
      'search_title': 'Search',
      'search_restaurants': 'Restaurants',
      'search_foods': 'Foods',
      'no_results': 'No results found for',
      'search_placeholder': 'Search food or restaurants...',
      // Restaurant & Food
      'add_to_cart': 'Add to Cart',
      'description': 'Description',
      'ingredients': 'Ingredients',
      'toppings': 'Extra Toppings',
      'rating': 'Rating',
      'reviews': 'Reviews',
      'delivery_time': 'Delivery Time',
      'menu': 'Menu',
      // Settings
      'settings': 'Settings',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      // Common
      'back': 'Back',
      'save': 'Save',
      'error': 'Error loading data',
      'loading': 'Loading...',
      'or': 'or',
    },
    'km': {
      // Nav
      'home': 'ទំព័រដើម',
      'favorites': 'ចូលចិត្ត',
      'cart': 'កន្ត្រក',
      'profile': 'គណនី',
      // Home
      'delivering_to': 'កំពុងដឹក',
      'address': '123 ផ្លូវមេ',
      'categories': 'ប្រភេទអាហារ',
      'popular_restaurants': 'ភោជនីយដ្ឋានពេញនិយម',
      'recommended_foods': 'អាហារណែនាំ',
      'see_all': 'មើលទាំងអស់',
      'special_offer': 'ការផ្តល់ជូនពិសេស',
      'offer_desc': 'ទទួលបានការបញ្ចុះតម្លៃ ៥០% លើការបញ្ជាទិញដំបូង!',
      'search_hint': 'ស្វែងរកអាហារ ឬ ភោជនីយដ្ឋាន...',
      'greeting': 'សួស្តី,',
      'order_now': 'បញ្ជាទិញឥឡូវ',
      'coming_soon': 'មកដល់ឆាប់ៗ',
      'subtotal': 'សរុបរង',
      'delivery_fee': 'ថ្លៃដឹកជញ្ជូន',
      'proceed_checkout': 'បន្តទៅទូទាត់',
      // Location
      'select_location': 'ជ្រើសរើសទីតាំង',
      'confirm_location': 'បញ្ជាក់ទីតាំង',
      'selected_address': 'អាសយដ្ឋានដែលបានជ្រើស',
      'tap_to_select_address': 'ចុចដើម្បីជ្រើសរើសអាសយដ្ឋានដឹកជញ្ជូន',
      'drag_map_hint': 'អូសផែនទីដើម្បីជ្រើសរើសទីតាំង',
      'location_permission_denied': 'មិនអនុញ្ញាតទីតាំង។ សូមបើក GPS។',
      'delivery_pnom_penh_only': 'ដឹកជញ្ជូនតែក្នុងទីក្រុងភ្នំពេញ ប្រទេសកម្ពុជា',
      'location_outside_pnom_penh': 'សូមជ្រើសរើសទីតាំងក្នុងទីក្រុងភ្នំពេញ',
      'location_must_be_cambodia': 'អាសយដ្ឋានត្រូវតែនៅប្រទេសកម្ពុជា',
      'location_must_be_pnom_penh': 'អាសយដ្ឋានត្រូវតែនៅទីក្រុងភ្នំពេញ',
      'location_outside_or_denied': 'GPS មិនអាចប្រើបាន ឬ អ្នកនៅក្រៅភ្នំពេញ។ សូមជ្រើសលើផែនទី។',
      'select_address_first': 'សូមជ្រើសរើសអាសយដ្ឋានដឹកជញ្ជូនជាមុនសិន',
      // Checkout
      'checkout_title': 'ទូទាត់ប្រាក់',
      'delivery_address': 'អាសយដ្ឋានដឹកជញ្ជូន',
      'payment_method': 'វិធីសាស្ត្រទូទាត់',
      'scan_to_pay': 'Scan QR ទូទាត់ (ACLEDA)',
      'verify_payment': 'ខ្ញុំបានទូទាត់ហើយ។ ផ្ទៀងផ្ទាត់',
      'payment_success': 'ទូទាត់ប្រាក់ជោគជ័យ!',
      'payment_verified': 'បានផ្ទៀងផ្ទាត់ការទូទាត់',
      'order_summary': 'សង្ខេបការបញ្ជាទិញ',
      'place_order': 'បញ្ជាទិញ',
      'placing_order': 'កំពុងបញ្ជាទិញ...',
      'complete_payment_first': 'សូមបញ្ចប់ការទូទាត់ QR និងផ្ទៀងផ្ទាត់ជាមុនសិន',
      'order_failed': 'បញ្ជាទិញមិនបានសម្រេច',
      'home_address': 'ផ្ទះ',
      'change': 'ផ្លាស់ប្តូរ',
      'add_address': 'បន្ថែមអាសយដ្ឋានថ្មី',
      'default_label': 'លំនាំដើម',
      // Login
      'welcome_text': 'សូមស្វាគមន៍មកកាន់ Food Delivery',
      'login_subtitle': 'ចូលគណនីដើម្បីបន្ត',
      'email': 'អាសយដ្ឋានអ៊ីមែល',
      'password': 'ពាក្យសម្ងាត់',
      'forgot_password': 'ភ្លេចពាក្យសម្ងាត់?',
      'login': 'ចូលគណនី',
      'cancel': 'បោះបង់',
      'no_account': 'មិនទាន់មានគណនី?',
      'register': 'ចុះឈ្មោះ',
      // Profile
      'profile_title': 'គណនីរបស់ខ្ញុំ',
      'edit_profile': 'កែប្រែប្រវត្តិរូប',
      'my_addresses': 'អាសយដ្ឋានរបស់ខ្ញុំ',
      'my_orders': 'ការបញ្ជាទិញរបស់ខ្ញុំ',
      'payment_methods': 'វិធីសាស្ត្រទូទាត់',
      'vouchers': 'គូប៉ុង',
      'notifications': 'ការជូនដំណឹង',
      'logout': 'ចាកចេញ',
      'guest_user': 'អ្នកប្រើប្រាស់ភ្ញៀវ',
      'no_email': 'គ្មានអ៊ីមែល',
      // Cart
      'cart_title': 'កន្ត្រករបស់ខ្ញុំ',
      'cart_empty': 'កន្ត្រករបស់អ្នកទទេ',
      'cart_empty_sub': 'បន្ថែមអាហារទៅក្នុងកន្ត្រករបស់អ្នក',
      'checkout': 'ទូទាត់ប្រាក់',
      'total': 'សរុប',
      'remove': 'លុបចេញ',
      // Search
      'search_title': 'ស្វែងរក',
      'search_restaurants': 'ភោជនីយដ្ឋាន',
      'search_foods': 'អាហារ',
      'no_results': 'រកមិនឃើញលទ្ធផលសម្រាប់',
      'search_placeholder': 'ស្វែងរកអាហារ ឬ ភោជនីយដ្ឋាន...',
      // Restaurant & Food
      'add_to_cart': 'បន្ថែមទៅកន្ត្រក',
      'description': 'ការពិពណ៌នា',
      'ingredients': 'គ្រឿងផ្សំ',
      'toppings': 'គ្រឿងបន្ថែម',
      'rating': 'ការវាយតម្លៃ',
      'reviews': 'មតិយោបល់',
      'delivery_time': 'ពេលវេលាដឹកជញ្ជូន',
      'menu': 'ម៉ឺនុយ',
      // Settings
      'settings': 'ការកំណត់',
      'dark_mode': 'របៀបងងឹត',
      'language': 'ភាសា',
      // Common
      'back': 'ត្រឡប់ក្រោយ',
      'save': 'រក្សាទុក',
      'error': 'មានបញ្ហាក្នុងការទាញទិន្នន័យ',
      'loading': 'កំពុងដំណើរការ...',
      'or': 'ឬ',
    },
  };
}
