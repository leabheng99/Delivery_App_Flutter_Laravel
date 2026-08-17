import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/colors.dart';
import '../../widgets/buttons/custom_button.dart';

import '../../core/services/auth_service.dart';
import '../home/main_layout_screen.dart';

import 'reset_password_screen.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final bool isPasswordReset;
  const OtpScreen({super.key, required this.email, this.isPasswordReset = false});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(4, (index) => TextEditingController());
  bool _isLoading = false;

  void _handleVerify() async {
    String otp = _controllers.map((c) => c.text).join();
    if (otp.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter the 4-digit code.')));
      return;
    }

    setState(() { _isLoading = true; });

    final result = widget.isPasswordReset
        ? await AuthService.verifyPasswordResetOtp(email: widget.email, otp: otp)
        : await AuthService.verifyOtp(email: widget.email, otp: otp);

    if (!mounted) return;

    setState(() { _isLoading = false; });

    if (result['success']) {
      if (mounted) {
        if (widget.isPasswordReset) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => ResetPasswordScreen(email: widget.email)),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainLayoutScreen()),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
    }
  }

  void _handleResend() async {
    setState(() { _isLoading = true; });
    
    final result = widget.isPasswordReset
        ? await AuthService.forgotPassword(email: widget.email)
        : await AuthService.resendOtp(email: widget.email);
    
    if (!mounted) return;

    setState(() { _isLoading = false; });
    
    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP resent successfully.')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
    }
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
                'OTP Verification',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: AppConstants.spacingS),
              Text(
                'Enter the verification code we just sent on your email address.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppConstants.spacingXxl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(4, (index) {
                  return SizedBox(
                    height: 68,
                    width: 64,
                    child: TextField(
                      controller: _controllers[index],
                      onChanged: (value) {
                        if (value.length == 1 && index < 3) {
                          FocusScope.of(context).nextFocus();
                        } else if (value.isEmpty && index > 0) {
                          FocusScope.of(context).previousFocus();
                        }
                      },
                      style: Theme.of(context).textTheme.displayMedium,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      decoration: InputDecoration(
                        counterText: "",
                        filled: true,
                        fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.radiusM),
                          borderSide: const BorderSide(color: AppColors.textSecondaryLight, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.radiusM),
                          borderSide: const BorderSide(color: AppColors.primary, width: 2),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              _isLoading 
                ? const Center(child: CircularProgressIndicator()) 
                : CustomButton(
                    text: 'Verify',
                    onPressed: _handleVerify,
                  ),
              const SizedBox(height: AppConstants.spacingXl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Didn't receive code? ", style: Theme.of(context).textTheme.bodyMedium),
                  GestureDetector(
                    onTap: _handleResend,
                    child: const Text(
                      'Resend',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
