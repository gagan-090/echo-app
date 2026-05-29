import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import 'package:share_plus/share_plus.dart';
import '../../../shared/providers/auth_provider.dart';

// Tabs
import '../../conversations/presentation/conversations_screen.dart';
import '../../calls/presentation/calls_history_screen.dart';
import '../../settings/presentation/settings_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  final int initialIndex;
  const MainScreen({super.key, this.initialIndex = 0});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final List<Widget> _screens = [
    const ConversationsScreen(),
    const CallsHistoryScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      floatingActionButton: _currentIndex == 0 || _currentIndex == 1
          ? FloatingActionButton(
              onPressed: () {
                if (_currentIndex == 0) {
                  _showAddMenu(context);
                } else if (_currentIndex == 1) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Select a chat to start a call.')),
                  );
                }
              },
              backgroundColor: AppColors.accent,
              child: Icon(_currentIndex == 0 ? Icons.chat : Icons.add_call, color: Colors.white),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.call_outlined),
            selectedIcon: Icon(Icons.call),
            label: 'Calls',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  void _showAddMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.accent,
                  child: Icon(Icons.person_add, color: Colors.white),
                ),
                title: const Text('Add Contact'),
                subtitle: const Text('Search users by Echo ID or email'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/add-contact');
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blueAccent,
                  child: Icon(Icons.contacts, color: Colors.white),
                ),
                title: const Text('From Phone Contacts'),
                subtitle: const Text('Find friends from your address book'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/phone-contacts');
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.online,
                  child: Icon(Icons.share, color: Colors.white),
                ),
                title: const Text('Invite a Friend'),
                subtitle: const Text('Share your link so they can register'),
                onTap: () {
                  Navigator.pop(context);
                  _shareInviteLink();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _shareInviteLink() {
    final user = ref.read(authProvider).user;
    if (user != null) {
      final inviteLink = 'https://echo.gaganshukla.in/login?ref=${user.echoId ?? user.id}';
      Share.share('Join me on Echo! Fast, secure, and beautiful messaging. $inviteLink');
    }
  }
}
