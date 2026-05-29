import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/providers/auth_provider.dart';
import '../../features/home/presentation/main_screen.dart';

// Dummy screens for now
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/login_screen.dart'; // Deprecated for AuthLandingScreen but keeping for now
import '../../features/auth/presentation/auth_landing_screen.dart';
import '../../features/auth/presentation/phone_entry_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/email_auth_screen.dart';
import '../../features/auth/presentation/email_verification_pending_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/qr_auth/presentation/qr_scanner_screen.dart';
import '../../features/conversations/presentation/conversations_screen.dart';
import '../../features/conversations/presentation/add_contact_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/chat/presentation/call_screen.dart';
import '../../features/home/presentation/phone_contacts_screen.dart';

import '../../features/settings/presentation/linked_devices_screen.dart';

import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

class ImageLightboxScreen extends StatelessWidget {
  final String imageUrl;
  const ImageLightboxScreen({super.key, required this.imageUrl});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Image Lightbox')));
}


final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isAuth = authState.user != null;
      final isSplash = state.matchedLocation == '/splash';
      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      if (authState.isLoading || isSplash) return null;
      if (!isAuth && !isAuthRoute) return '/auth';
      if (isAuth && isAuthRoute) return '/';
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: '/login', // Will redirect to /auth
        redirect: (context, state) => '/auth',
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthLandingScreen(),
        routes: [
          GoRoute(
            path: 'phone',
            builder: (context, state) => const PhoneEntryScreen(),
          ),
          GoRoute(
            path: 'otp',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>? ?? {};
              return OtpScreen(
                phoneNumber: extra['phoneNumber'] as String? ?? '',
                purpose: extra['purpose'] as String? ?? 'phone_login',
              );
            },
          ),
          GoRoute(
            path: 'email',
            builder: (context, state) => const EmailAuthScreen(),
          ),
          GoRoute(
            path: 'email-pending',
            builder: (context, state) {
              final email = state.extra as String? ?? '';
              return EmailVerificationPendingScreen(email: email);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/qr-scanner',
        builder: (context, state) => const QrScannerScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ConversationsScreen(),
        routes: [
          GoRoute(
            path: ':convId',
            builder: (context, state) {
              final convId = state.pathParameters['convId']!;
              return ChatScreen(convId: convId);
            },
            routes: [
              GoRoute(
                path: 'call',
                builder: (context, state) {
                  final convId = state.pathParameters['convId']!;
                  final isVideo = state.uri.queryParameters['video'] == 'true';
                  return CallScreen(convId: convId, isVideo: isVideo);
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/add-contact',
        builder: (context, state) => const AddContactScreen(),
      ),
      GoRoute(
        path: '/phone-contacts',
        builder: (context, state) => const PhoneContactsScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'devices',
            builder: (context, state) => const LinkedDevicesScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/image',
        builder: (context, state) {
          final imageUrl = state.uri.queryParameters['url'] ?? '';
          return ImageLightboxScreen(imageUrl: imageUrl);
        },
      ),
    ],
  );
});
