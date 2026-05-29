import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_dimensions.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscureText = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) return;
    
    setState(() => _isLoading = true);
    
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 1));
    
    if (mounted) {
      setState(() => _isLoading = false);
      context.go('/chat');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.space2XL),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 80),
                  // Logo & Header
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.waves, color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: AppDimensions.spaceSM),
                  const Text('Echo', style: AppTypography.displayLarge),
                  const SizedBox(height: AppDimensions.spaceXS),
                  Text(
                    'Clear conversations.',
                    style: AppTypography.emptyState.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 40),
                  
                  // Form
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.email_outlined, color: AppColors.accent),
                      hintText: 'Email',
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscureText,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _handleLogin(),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline, color: AppColors.accent),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureText ? Icons.visibility_off : Icons.visibility,
                          color: AppColors.textMuted,
                        ),
                        onPressed: () => setState(() => _obscureText = !_obscureText),
                      ),
                      hintText: 'Password',
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  
                  // Forgot Password (Placeholder)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: Text(
                        'Forgot password?',
                        style: AppTypography.bodyMedium.copyWith(color: AppColors.accent),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.space2XL),
                  
                  // Sign In Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    child: _isLoading 
                      ? const SizedBox(
                          height: 20, 
                          width: 20, 
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Sign In'),
                  ),
                  const SizedBox(height: AppDimensions.space3XL),
                  
                  // QR Login Separator
                  Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceMD),
                        child: Text('or', style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted)),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.space2XL),
                  
                  // QR Scan Link (for web session)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.qr_code_scanner, color: AppColors.accent),
                    label: Text(
                      'Scan QR to link web session',
                      style: AppTypography.bodyLarge.copyWith(color: AppColors.textPrimary),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      side: const BorderSide(color: AppColors.borderDefault),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                      ),
                    ),
                    onPressed: () => context.push('/qr-scanner'),
                  ),
                  
                  const SizedBox(height: 60),
                  Text('Echo v1.0.0', style: AppTypography.bodySmall),
                  const SizedBox(height: AppDimensions.spaceMD),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
