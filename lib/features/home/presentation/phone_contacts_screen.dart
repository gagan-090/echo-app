import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/providers/auth_provider.dart';

class PhoneContactsScreen extends ConsumerStatefulWidget {
  const PhoneContactsScreen({super.key});

  @override
  ConsumerState<PhoneContactsScreen> createState() => _PhoneContactsScreenState();
}

class _PhoneContactsScreenState extends ConsumerState<PhoneContactsScreen> {
  List<Contact>? _contacts;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  Future<void> _fetchContacts() async {
    final status = await FlutterContacts.permissions.request(PermissionType.read);
    if (status != PermissionStatus.granted) {
      setState(() => _permissionDenied = true);
    } else {
      final contacts = await FlutterContacts.getAll(properties: {ContactProperty.phone});
      setState(() => _contacts = contacts);
    }
  }

  void _inviteContact(Contact contact) {
    final user = ref.read(authProvider).user;
    if (user != null) {
      final inviteLink = 'https://echo.gaganshukla.in/login?ref=${user.echoId ?? user.id}';
      
      String phone = '';
      if (contact.phones.isNotEmpty) {
        phone = contact.phones.first.number;
      }
      
      // Share text intent, but we can also use url_launcher to open sms: directly
      Share.share('Join me on Echo! Fast, secure, and beautiful messaging. $inviteLink');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_permissionDenied) {
      return Scaffold(
        appBar: AppBar(title: const Text('Phone Contacts')),
        body: const Center(child: Text('Permission denied')),
      );
    }
    if (_contacts == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Phone Contacts')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Phone Contacts')),
      body: ListView.builder(
        itemCount: _contacts!.length,
        itemBuilder: (context, i) {
          final contact = _contacts![i];
          final displayName = contact.displayName ?? 'Unknown';
          final phone = contact.phones.isNotEmpty ? contact.phones.first.number : 'No number';
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.accent.withAlpha(50),
              child: Text(displayName.isNotEmpty ? displayName[0].toUpperCase() : '?', style: const TextStyle(color: AppColors.accent)),
            ),
            title: Text(displayName),
            subtitle: Text(phone),
            trailing: TextButton(
              onPressed: () => _inviteContact(contact),
              child: const Text('Invite'),
            ),
          );
        },
      ),
    );
  }
}
