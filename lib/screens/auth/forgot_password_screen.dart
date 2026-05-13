import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:provider/provider.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/utils/validator.dart';
import 'package:travel_tawau/widgets/custom_button.dart';
import 'package:travel_tawau/providers/auth_provider.dart';

/// Forgot Password Screen
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final result =
        await authProvider.forgotPassword(_emailController.text.trim());

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() => _emailSent = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to send reset email'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot Password'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.back(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacing24),
          child: _emailSent ? _buildSuccessView() : _buildFormView(),
        ),
      ),
    );
  }

  Widget _buildSuccessView() {
    return Column(
      children: [
        const SizedBox(height: AppTheme.spacing48),
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppTheme.success.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read,
            size: 50,
            color: AppTheme.success,
          ),
        ),
        const SizedBox(height: AppTheme.spacing24),
        Text('Check Your Email', style: AppTheme.h2),
        const SizedBox(height: AppTheme.spacing12),
        Text(
          'We\'ve sent a password reset link to\n${_emailController.text}',
          style: AppTheme.bodyMedium.copyWith(color: AppTheme.grey600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppTheme.spacing32),
        CustomButton(
          text: 'Back to Login',
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
          width: double.infinity,
        ),
        const SizedBox(height: AppTheme.spacing16),
        TextButton(
          onPressed: () => setState(() => _emailSent = false),
          child: const Text('Didn\'t receive email? Try again'),
        ),
      ],
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          const SizedBox(height: AppTheme.spacing48),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_reset,
              size: 50,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: AppTheme.spacing24),
          Text('Reset Password', style: AppTheme.h2),
          const SizedBox(height: AppTheme.spacing12),
          Text(
            'Enter your email address and we\'ll send you a link to reset your password.',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.grey600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacing32),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'you@example.com',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: Validator.email,
          ),
          const SizedBox(height: AppTheme.spacing24),
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return CustomButton(
                text: 'Send Reset Link',
                onPressed: _handleSubmit,
                isLoading: authProvider.isLoading,
                width: double.infinity,
              );
            },
          ),
          const SizedBox(height: AppTheme.spacing16),
          TextButton(
            onPressed: () => AppNav.back(context),
            child: const Text('Back to Login'),
          ),
        ],
      ),
    );
  }
}
