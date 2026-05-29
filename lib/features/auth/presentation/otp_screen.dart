import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:sms_autofill/sms_autofill.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_dimensions.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String purpose;
  
  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.purpose,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with CodeAutoFill {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();
  
  bool _isVerifying = false;
  bool _isError = false;
  bool _isSuccess = false;
  String _errorMessage = '';
  
  // Resend timer
  int _secondsRemaining = 60;
  Timer? _timer;

  @override
  void codeUpdated() {
    if (code != null && code!.length == 6) {
      _pinController.text = code!;
      _verifyOtp(code!);
    }
  }

  @override
  void initState() {
    super.initState();
    listenForCode();
    _startTimer();
  }

  void _startTimer() {
    _secondsRemaining = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    cancel(); // cancel CodeAutoFill
    _pinController.dispose();
    _focusNode.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _verifyOtp(String code) async {
    setState(() {
      _isVerifying = true;
      _isError = false;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    if (code == '123456') { // Mock success
      HapticFeedback.mediumImpact();
      setState(() {
        _isVerifying = false;
        _isSuccess = true;
      });
      
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) context.go('/chat');
    } else { // Mock error
      HapticFeedback.heavyImpact();
      setState(() {
        _isVerifying = false;
        _isError = true;
        _errorMessage = 'Incorrect code. 2 attempts remaining.';
      });
      _pinController.clear();
      _focusNode.requestFocus();
    }
  }

  void _resendCode() {
    _startTimer();
    // Simulate API call to resend OTP
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('New code sent to ${widget.phoneNumber}')),
    );
    listenForCode(); // Restart listener
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 48,
      height: 56,
      textStyle: AppTypography.titleLarge,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderDefault, width: 1.5),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.accent, width: 2),
    );

    final submittedPinTheme = defaultPinTheme.copyDecorationWith(
      color: AppColors.accentLight,
      border: Border.all(color: AppColors.accentLight, width: 1.5),
    );

    final errorPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColors.danger, width: 1.5),
    );

    final successPinTheme = defaultPinTheme.copyDecorationWith(
      color: AppColors.online,
      border: Border.all(color: AppColors.online, width: 1.5),
    ).copyWith(
      textStyle: AppTypography.titleLarge.copyWith(color: Colors.white),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.space2XL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Header
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.accentLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.message, color: AppColors.accent, size: 32),
            ),
            const SizedBox(height: AppDimensions.spaceXL),
            const Text('Enter verification code', style: AppTypography.titleLarge),
            const SizedBox(height: AppDimensions.spaceSM),
            Text(
              'We sent a code to',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => context.pop(),
              child: Text(
                widget.phoneNumber,
                style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: AppDimensions.space3XL),

            // OTP Input
            Pinput(
              length: 6,
              controller: _pinController,
              focusNode: _focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              defaultPinTheme: _isSuccess ? successPinTheme : defaultPinTheme,
              focusedPinTheme: _isSuccess ? successPinTheme : focusedPinTheme,
              submittedPinTheme: _isSuccess ? successPinTheme : submittedPinTheme,
              errorPinTheme: errorPinTheme,
              forceErrorState: _isError,
              onCompleted: _verifyOtp,
            ),
            
            const SizedBox(height: AppDimensions.spaceMD),
            
            // Status messages
            if (_isVerifying)
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent)),
                  SizedBox(width: 8),
                  Text('Verifying...', style: TextStyle(color: AppColors.accent)),
                ],
              ),
              
            if (_isError)
              Text(
                _errorMessage,
                style: AppTypography.bodyMedium.copyWith(color: AppColors.danger),
              ),
              
            if (_isSuccess)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: AppColors.online, size: 20),
                  const SizedBox(width: 8),
                  Text('Verified!', style: AppTypography.bodyMedium.copyWith(color: AppColors.online)),
                ],
              ),
              
            const SizedBox(height: AppDimensions.space3XL),
            
            // Resend logic
            if (_secondsRemaining > 0)
              Text(
                'Resend code in ${_secondsRemaining}s',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
              )
            else
              Column(
                children: [
                  Text('Didn\'t receive the code?', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
                  TextButton(
                    onPressed: _resendCode,
                    child: Text('Resend via SMS', style: AppTypography.labelMedium.copyWith(color: AppColors.accent)),
                  ),
                ],
              ),
              
            const SizedBox(height: 60),
            Text(
              'Message and data rates may apply',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
