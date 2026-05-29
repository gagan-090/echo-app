import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_dimensions.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final _nameController = TextEditingController();
  
  int _currentPage = 0;
  bool _isLoading = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_nameController.text.trim().isEmpty) return;
    
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _completeOnboarding() async {
    setState(() => _isLoading = true);
    // Simulate API: PATCH /users/me { display_name, avatar_url }
    await Future.delayed(const Duration(seconds: 1));
    
    if (mounted) {
      setState(() => _isLoading = false);
      context.go('/chat');
    }
  }

  Widget _buildStep1() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.space2XL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("What's your name?", style: AppTypography.titleLarge),
          const SizedBox(height: AppDimensions.spaceSM),
          Text(
            "This is how you'll appear to others in Echo",
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.space3XL),
          
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _nextPage(),
            decoration: const InputDecoration(
              hintText: 'Display name',
              counterText: '',
            ),
          ),
          
          const SizedBox(height: AppDimensions.space3XL),
          ElevatedButton(
            onPressed: _nameController.text.trim().isEmpty ? null : _nextPage,
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.space2XL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Add a profile photo", style: AppTypography.titleLarge),
          const SizedBox(height: AppDimensions.spaceSM),
          Text(
            "Optional — you can add one later",
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.space3XL),
          
          GestureDetector(
            onTap: () {
              // TODO: Implement image picker
            },
            child: Stack(
              children: [
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, color: AppColors.accent, size: 60),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppDimensions.space3XL),
          
          ElevatedButton(
            onPressed: _isLoading ? null : _completeOnboarding,
            child: _isLoading 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Text('Save and Continue'),
          ),
          
          const SizedBox(height: AppDimensions.spaceLG),
          
          TextButton(
            onPressed: _completeOnboarding,
            child: Text('Skip for now', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _currentPage == 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              )
            : null, // Don't allow backing out of onboarding step 1
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(), // Only manual nav
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  _buildStep1(),
                  _buildStep2(),
                ],
              ),
            ),
            
            // Progress Indicator
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(2, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? AppColors.accent : AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
