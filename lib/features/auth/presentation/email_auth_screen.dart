import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/network/api_client.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/conversations_provider.dart';
import '../../../shared/providers/calls_provider.dart';
import '../../../shared/models/user_model.dart';

class EmailAuthScreen extends ConsumerStatefulWidget {
  const EmailAuthScreen({super.key});

  @override
  ConsumerState<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends ConsumerState<EmailAuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Login Controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  
  // Register Controllers
  final _regNameController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();
  final _regConfirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscureLoginPassword = true;
  bool _obscureRegPassword = true;
  bool _obscureRegConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regNameController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regConfirmPasswordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_loginEmailController.text.isEmpty || _loginPasswordController.text.isEmpty) return;
    
    setState(() => _isLoading = true);
    
    try {
      final response = await http.post(
        Uri.parse('${ApiClient.baseUrl}/auth/email/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _loginEmailController.text.trim(),
          'password': _loginPasswordController.text,
        }),
      );
      
      if (mounted) {
        setState(() => _isLoading = false);
        final data = jsonDecode(response.body);
        
        if (response.statusCode == 200) {
          final accessToken = data['data']['accessToken'];
          final userMap = data['data']['user'];
          
          if (accessToken != null) {
            await ApiClient().saveToken(accessToken);
          }
          if (userMap != null) {
            ref.read(authProvider.notifier).setAuthData(UserModel.fromJson(userMap));
          }
          
          // Clear any old cached errors (like 401) so they don't instantly log the user out
          ref.invalidate(conversationsProvider);
          ref.invalidate(callsProvider);
          
          context.go('/');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Login failed'), backgroundColor: AppColors.danger),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  void _handleRegister() async {
    if (_regNameController.text.isEmpty || _regEmailController.text.isEmpty || 
        _regPasswordController.text.isEmpty || _regConfirmPasswordController.text.isEmpty) return;
        
    if (_regPasswordController.text != _regConfirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match'), backgroundColor: AppColors.danger),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final response = await http.post(
        Uri.parse('${ApiClient.baseUrl}/auth/email/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _regEmailController.text.trim(),
          'password': _regPasswordController.text,
          'display_name': _regNameController.text.trim(),
        }),
      );
      
      if (mounted) {
        setState(() => _isLoading = false);
        final data = jsonDecode(response.body);
        
        if (response.statusCode == 200 || response.statusCode == 201) {
          context.push('/auth/email-pending', extra: _regEmailController.text);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? 'Registration failed'), backgroundColor: AppColors.danger),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool isPassword = false,
    bool? obscureText,
    VoidCallback? onToggleVisibility,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText ?? false,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.accent),
        suffixIcon: isPassword ? IconButton(
          icon: Icon((obscureText ?? true) ? Icons.visibility_off : Icons.visibility, color: Colors.black54),
          onPressed: onToggleVisibility,
        ) : null,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.black38),
        filled: true,
        fillColor: Colors.white.withAlpha(200),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.withAlpha(50)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
      ),
    );
  }

  Widget _buildLoginTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.space2XL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppDimensions.spaceXL),
          const Text('Welcome back', style: AppTypography.titleLarge, textAlign: TextAlign.center)
              .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
          const SizedBox(height: AppDimensions.spaceSM),
          Text('Sign in to your Echo account', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted), textAlign: TextAlign.center)
              .animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimensions.space3XL),
          
          _buildTextField(
            controller: _loginEmailController,
            icon: Icons.email_outlined,
            hint: 'Email',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimensions.spaceMD),
          _buildTextField(
            controller: _loginPasswordController,
            icon: Icons.lock_outline,
            hint: 'Password',
            isPassword: true,
            obscureText: _obscureLoginPassword,
            onToggleVisibility: () => setState(() => _obscureLoginPassword = !_obscureLoginPassword),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _handleLogin(),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: AppDimensions.spaceSM),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {},
              child: Text('Forgot password?', style: AppTypography.bodyMedium.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold)),
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: AppDimensions.spaceXL),
          
          ElevatedButton(
            onPressed: _isLoading ? null : _handleLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              shadowColor: AppColors.accent.withAlpha(100),
            ),
            child: _isLoading 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildRegisterTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.space2XL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppDimensions.spaceXL),
          const Text('Create account', style: AppTypography.titleLarge, textAlign: TextAlign.center)
              .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
          const SizedBox(height: AppDimensions.spaceSM),
          Text('Join Echo and start chatting', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted), textAlign: TextAlign.center)
              .animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimensions.space3XL),
          
          _buildTextField(
            controller: _regNameController,
            icon: Icons.person_outline,
            hint: 'Display Name',
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimensions.spaceMD),
          _buildTextField(
            controller: _regEmailController,
            icon: Icons.email_outlined,
            hint: 'Email',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimensions.spaceMD),
          _buildTextField(
            controller: _regPasswordController,
            icon: Icons.lock_outline,
            hint: 'Password',
            isPassword: true,
            obscureText: _obscureRegPassword,
            onToggleVisibility: () => setState(() => _obscureRegPassword = !_obscureRegPassword),
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: AppDimensions.spaceXS),
          _buildPasswordStrength(_regPasswordController.text).animate().fadeIn(delay: 450.ms),
          const SizedBox(height: AppDimensions.spaceMD),
          
          _buildTextField(
            controller: _regConfirmPasswordController,
            icon: Icons.lock_outline,
            hint: 'Confirm Password',
            isPassword: true,
            obscureText: _obscureRegConfirmPassword,
            onToggleVisibility: () => setState(() => _obscureRegConfirmPassword = !_obscureRegConfirmPassword),
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _handleRegister(),
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: AppDimensions.space2XL),
          ElevatedButton(
            onPressed: _isLoading ? null : _handleRegister,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              shadowColor: AppColors.accent.withAlpha(100),
            ),
            child: _isLoading 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Create Account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildPasswordStrength(String password) {
    if (password.isEmpty) return const SizedBox.shrink();
    
    int score = 0;
    if (password.length >= 8) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;

    Color color;
    String text;
    switch (score) {
      case 0:
      case 1:
        color = AppColors.danger;
        text = 'Weak';
        break;
      case 2:
        color = Colors.orange;
        text = 'Fair';
        break;
      case 3:
        color = Colors.yellow.shade700;
        text = 'Good';
        break;
      case 4:
        color = AppColors.online;
        text = 'Strong';
        break;
      default:
        color = AppColors.danger;
        text = 'Weak';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: List.generate(4, (index) {
                return Expanded(
                  child: AnimatedContainer(
                    duration: 300.ms,
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: index < score ? color : Colors.grey.withAlpha(50),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 8),
          Text(text, style: AppTypography.bodySmall.copyWith(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(150),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new, size: 18),
          ),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(150),
              borderRadius: BorderRadius.circular(24),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: AppColors.accent,
                boxShadow: [
                  BoxShadow(color: AppColors.accent.withAlpha(80), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.black54,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'Sign In'),
                Tab(text: 'Register'),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Subtle background decoration
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: AppColors.accentLight.withAlpha(60),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: const SizedBox(),
            ),
          ),
          SafeArea(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLoginTab(),
                _buildRegisterTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
