import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../widgets/components/custom_text_field.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/biometric_service.dart';
import '../home/main_layout_screen.dart';
import '../admin/dashboard/admin_dashboard_screen.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isBiometricAvailable = false;
  bool _isBiometricEnabled = false;

  // Typewriter effect
  final String _fullText = 'Welcome to Food Delivery';
  int _charCount = 0;
  Timer? _typewriterTimer;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
    _startTypewriter();
  }

  void _startTypewriter() {
    _charCount = 0;
    _typewriterTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (!mounted) { timer.cancel(); return; }
      if (_charCount < _fullText.length) {
        setState(() => _charCount++);
      } else {
        // Pause 1.5s at full text, then restart from F
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) _startTypewriter();
        });
      }
    });
  }

  Future<void> _checkBiometric() async {
    final available = await BiometricService.isAvailable();
    final enabled = await BiometricService.isBiometricEnabled();
    setState(() {
      _isBiometricAvailable = available;
      _isBiometricEnabled = enabled;
    });
  }

  void _navigateByRole() {
    final role = AuthService.currentUser?['role'];
    if (role == 'Admin' || role == 'Staff') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainLayoutScreen()),
      );
    }
  }

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter email and password')));
      return;
    }

    setState(() { _isLoading = true; });

    final result = await AuthService.login(email: email, password: password);

    if (!mounted) return;

    setState(() { _isLoading = false; });

    if (result['success']) {
      _navigateByRole();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
    }
  }

  Future<void> _handleBiometricLogin() async {
    setState(() { _isLoading = true; });

    final authenticated = await BiometricService.authenticate();

    if (!mounted) return;

    if (authenticated) {
      // Load saved session from SharedPreferences
      final hasSession = await AuthService.loadSession();
      if (!mounted) return;

      if (!hasSession || AuthService.currentUser == null) {
        setState(() { _isLoading = false; });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login with email first, then enable biometric.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      setState(() { _isLoading = false; });
      _navigateByRole();
    } else {
      setState(() { _isLoading = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Biometric authentication failed. Please use email and password.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryLight,
              Theme.of(context).scaffoldBackgroundColor,
              Theme.of(context).scaffoldBackgroundColor,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.35, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingXl),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppConstants.spacingXl),
              Center(
                child: Image.asset('assets/images/Food_Logo.png', height: 120),
              ),
              const SizedBox(height: AppConstants.spacingL),
              // Typewriter: reveal letter by letter with gradient, always 1 line
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF1a1a1a), Color(0xFFFF6B00)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ).createShader(bounds),
                  child: Text(
                    _fullText.substring(0, _charCount),
                    maxLines: 1,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white, // required for ShaderMask to work
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingS),
              Text(
                'Login to continue using Food Delivery',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppConstants.spacingL),
              CustomTextField(
                hintText: 'Email Address',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
              ),
              const SizedBox(height: AppConstants.spacingL),
              CustomTextField(
                hintText: 'Password',
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                controller: _passwordController,
              ),
              const SizedBox(height: AppConstants.spacingS),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                    );
                  },
                  child: const Text('Forgot Password?', style: TextStyle(color: AppColors.primary)),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXs),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                      text: 'Login',
                      onPressed: _handleLogin,
                    ),
              const SizedBox(height: AppConstants.spacingM),
              // Cancel button — clears fields and dismisses keyboard
              CustomButton(
                text: 'Cancel',
                isPrimary: false,
                onPressed: _isLoading
                    ? () {}
                    : () {
                        _emailController.clear();
                        _passwordController.clear();
                        FocusScope.of(context).unfocus();
                      },
              ),
              if (_isBiometricAvailable && _isBiometricEnabled) ...[
                const SizedBox(height: AppConstants.spacingL),
                Center(
                  child: Column(
                    children: [
                      const Text('or', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: AppConstants.spacingM),
                      GestureDetector(
                        onTap: _isLoading ? null : _handleBiometricLogin,
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary.withOpacity(0.1),
                            border: Border.all(color: AppColors.primary, width: 2),
                          ),
                          child: const Icon(Icons.fingerprint, size: 40, color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingS),
                      const Text(
                        'Biometric Login',
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.spacingXl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account? ", style: Theme.of(context).textTheme.bodyMedium),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                    child: const Text(
                      'Register',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              )
            ],
            ),
          ),
        ),
      ),
    );
  }
}
