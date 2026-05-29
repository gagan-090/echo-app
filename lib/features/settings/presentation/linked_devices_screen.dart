import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/network/api_client.dart';

class LinkedDevicesScreen extends StatefulWidget {
  const LinkedDevicesScreen({super.key});

  @override
  State<LinkedDevicesScreen> createState() => _LinkedDevicesScreenState();
}

class _LinkedDevicesScreenState extends State<LinkedDevicesScreen> {
  final ApiClient _apiClient = ApiClient();
  List<dynamic> _devices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDevices();
  }

  Future<void> _fetchDevices() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiClient.get('/auth/linked-devices');
      if (mounted) {
        setState(() {
          _devices = response['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load devices: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  Future<void> _logoutDevice(String sessionId) async {
    try {
      await _apiClient.delete('/auth/linked-devices/$sessionId');
      _fetchDevices(); // Refresh list
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Device logged out')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to logout: $e'), backgroundColor: AppColors.danger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Linked Devices', style: AppTypography.titleLarge),
        backgroundColor: AppColors.bgElevated,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _devices.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.devices, size: 64, color: AppColors.textMuted.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      Text('No linked devices', style: AppTypography.titleMedium.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      Text('Use Echo on the web by linking a device.', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _devices.length,
                  itemBuilder: (context, index) {
                    final device = _devices[index];
                    return ListTile(
                      leading: const Icon(Icons.computer, color: AppColors.accent),
                      title: Text(device['web_user_agent'] ?? 'Unknown Browser', style: AppTypography.bodyLarge),
                      subtitle: Text('Last active: ${device['confirmed_at'] != null ? DateTime.parse(device['confirmed_at']).toLocal().toString().split('.')[0] : 'Unknown'}', style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)),
                      trailing: IconButton(
                        icon: const Icon(Icons.logout, color: AppColors.danger),
                        onPressed: () => _logoutDevice(device['id']),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/qr-scanner');
          _fetchDevices(); // Refresh when returning
        },
        backgroundColor: AppColors.accent,
        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
        label: const Text('Link a Device', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
