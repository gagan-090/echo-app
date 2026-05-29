import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_dimensions.dart';

class PhoneEntryScreen extends StatefulWidget {
  const PhoneEntryScreen({super.key});

  @override
  State<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends State<PhoneEntryScreen> {
  final _phoneController = TextEditingController();
  Country _selectedCountry = CountryService().findByCode('IN')!;
  bool _isLoading = false;
  bool _isValid = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _validatePhone(String value) {
    setState(() {
      _isValid = value.trim().length >= 7;
    });
  }

  void _sendOtp() async {
    if (!_isValid) return;
    
    setState(() => _isLoading = true);
    
    final phoneNumber = '+${_selectedCountry.phoneCode}${_phoneController.text.trim()}';
    
    await Future.delayed(const Duration(seconds: 1)); // Mock API
    
    if (mounted) {
      setState(() => _isLoading = false);
      context.push('/auth/otp', extra: {
        'phoneNumber': phoneNumber,
        'purpose': 'phone_login', 
      });
    }
  }

  void _showCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      countryListTheme: CountryListThemeData(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        bottomSheetHeight: MediaQuery.of(context).size.height * 0.8,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      onSelect: (Country country) {
        setState(() {
          _selectedCountry = country;
        });
      },
    );
  }

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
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
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.accentLight.withAlpha(100), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: const Icon(Icons.phone_iphone_rounded, color: AppColors.accent, size: 36),
            ).animate().scale(delay: 100.ms, duration: 600.ms, curve: Curves.easeOutBack),
            
            const SizedBox(height: AppDimensions.spaceXL),
            
            const Text('Enter your phone number', style: AppTypography.titleLarge, textAlign: TextAlign.center)
                .animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic),
            
            const SizedBox(height: AppDimensions.spaceSM),
            
            Text(
              'We\'ll send a 6-digit verification code',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
            
            const SizedBox(height: AppDimensions.space3XL),

            // Phone Input Container
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _isValid ? AppColors.accent : AppColors.borderDefault, width: 1.5),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: Row(
                children: [
                  // Country Code Picker
                  InkWell(
                    onTap: _showCountryPicker,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_selectedCountry.flagEmoji, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text('+${_selectedCountry.phoneCode}', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down, color: Colors.black54, size: 20),
                        ],
                      ),
                    ),
                  ),
                  
                  // Divider
                  Container(width: 1, height: 32, color: AppColors.borderDefault),
                  
                  // Phone Input
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      autofocus: true,
                      onChanged: _validatePhone,
                      style: AppTypography.displayLarge.copyWith(fontSize: 20, color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Phone number',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        fillColor: Colors.transparent,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        hintStyle: AppTypography.displayLarge.copyWith(fontSize: 20, color: Colors.black38),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
            
            const SizedBox(height: AppDimensions.space3XL),
            
            // Continue Button
            ElevatedButton(
              onPressed: _isValid && !_isLoading ? _sendOtp : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: _isValid ? 4 : 0,
              ),
              child: _isLoading
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Send OTP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),
            
            const SizedBox(height: AppDimensions.space2XL),
            
            // Switch to Email link
            TextButton(
              onPressed: () => context.pushReplacement('/auth/email'),
              child: Text(
                'Already have an account? Use email →',
                style: AppTypography.bodyMedium.copyWith(color: AppColors.accent, fontWeight: FontWeight.bold),
              ),
            ).animate().fadeIn(delay: 600.ms),
          ],
        ),
      ),
    );
  }
}
