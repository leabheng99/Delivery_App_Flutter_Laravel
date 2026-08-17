import 'package:go_router/go_router.dart';
import '../../features/authentication/splash_screen.dart';
import '../../features/authentication/login_screen.dart';
import '../../features/home/main_layout_screen.dart';
import '../../features/admin/dashboard/admin_dashboard_screen.dart';
import '../../features/admin/categories/category_list_screen.dart';
import '../../features/admin/products/product_list_screen.dart';


final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const MainLayoutScreen(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboardScreen(),
      routes: [
        GoRoute(
          path: 'categories',
          builder: (context, state) => const CategoryListScreen(),
        ),
        GoRoute(
          path: 'products',
          builder: (context, state) => const ProductListScreen(),
        ),
      ]
    ),
  ],
);
