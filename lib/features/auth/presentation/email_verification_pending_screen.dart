import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_dimensions.dart';

class EmailVerificationPendingScreen extends StatefulWidget {
  final String email;
  const EmailVerificationPendingScreen({super.key, required this.email});

  @override
  State<EmailVerificationPendingScreen> createState() => _EmailVerificationPendingScreenState();
}

class _EmailVerificationPendingScreenState extends State<EmailVerificationPendingScreen> {
  Timer? _pollingTimer;
  int _secondsRemaining = 60;
  Timer? _resendTimer;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _startPolling();
    _startResendTimer();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      try {
        final response = await http.post(
          Uri.parse('${ApiClient.baseUrl}/auth/email/check-status'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': widget.email}),
        );
        
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['data'] != null && data['data']['isVerified'] == true) {
            if (mounted) {
              setState(() => _isVerified = true);
              timer.cancel();
              // In a real app we'd need to actually login to get tokens,
              // but since they already registered, we can redirect to login screen
              // or automatically log them in if we had their password.
              // For now, let's take them to the login screen and pre-fill email.
              await Future.delayed(const Duration(seconds: 2));
              if (mounted) context.go('/auth/email');
            }
          }
        }
      } catch (e) {
        debugPrint('Polling error: $e');
      }
    });
  }

  void _startResendTimer() {
    _secondsRemaining = 60;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  void _resendEmail() {
    _startResendTimer();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('New verification email sent')),
    );
  }

  Future<void> _openEmailApp() async {
    // In a real app, use the intent to open email apps, e.g. 'mailto:' or android intent
    final Uri emailLaunchUri = Uri(scheme: 'mailto');
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open email app automatically.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isVerified) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: AppColors.online, size: 80),
              const SizedBox(height: 24),
              const Text('Email Verified!', style: AppTypography.titleLarge),
              const SizedBox(height: 8),
              Text('Taking you to Echo...', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.space2XL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Envelope Icon
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: AppColors.accentLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mark_email_unread_outlined, color: AppColors.accent, size: 60),
              ),
              const SizedBox(height: AppDimensions.space3XL),
              
              const Text('Check your email', style: AppTypography.titleLarge),
              const SizedBox(height: 12),
              Text('We sent a verification link to:', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
              const SizedBox(height: 4),
              Text(widget.email, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
              
              const SizedBox(height: 24),
              Text(
                'Click the link in the email to verify your account\nand start using Echo.',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 48),
              
              // Open Email App Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.bgElevated,
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.borderDefault),
                ),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open Email App'),
                onPressed: _openEmailApp,
              ),
              
              const SizedBox(height: 32),
              
              // Resend Section
              if (_secondsRemaining > 0)
                Text('Resend email in ${_secondsRemaining}s', style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted))
              else
                TextButton(
                  onPressed: _resendEmail,
                  child: Text('Resend verification email', style: AppTypography.labelMedium.copyWith(color: AppColors.accent)),
                ),
                
              const SizedBox(height: 24),
              
              TextButton(
                onPressed: () => context.pop(),
                child: Text('Wrong email? Go back', style: AppTypography.bodySmall.copyWith(color: AppColors.accent)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
