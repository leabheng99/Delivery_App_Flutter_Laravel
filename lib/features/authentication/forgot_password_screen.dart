import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../widgets/components/custom_text_field.dart';
import 'otp_screen.dart';

import '../../core/services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  void _handleSendCode() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your email address')));
      return;
    }

    setState(() { _isLoading = true; });

    final result = await AuthService.forgotPassword(email: email);

    if (!mounted) return;

    setState(() { _isLoading = false; });

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OtpScreen(email: email, isPasswordReset: true)),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Forgot Password',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: AppConstants.spacingS),
              Text(
                'Enter your email address to receive a verification code.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppConstants.spacingXxl),
              CustomTextField(
                hintText: 'Email Address',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
              ),
              const SizedBox(height: AppConstants.spacingXl),
              _isLoading ? const Center(child: CircularProgressIndicator()) : CustomButton(
                text: 'Send Code',
                onPressed: _handleSendCode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
