import 'package:flutter/material.dart';
import 'package:travel_tawau/utils/app_nav.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_tawau/config/app_theme.dart';
import 'package:travel_tawau/config/app_config.dart';
import 'package:travel_tawau/services/api_client.dart';
import 'package:travel_tawau/utils/formatter.dart';
/// User Management Screen - Admin view/manage all users
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final ApiClient _api = ApiClient();
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  String _filterRole = 'all';

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final snap = await FirebaseFirestore.instance.collection('users').get();
      _users = snap.docs.map((doc) {
        final data = doc.data();
        data['user_id'] = doc.id; // Map document ID to user_id for the UI
        return data;
      }).toList();
    } catch (e) {
      debugPrint('Error loading users: $e');
    }
    setState(() => _isLoading = false);
  }

  List<Map<String, dynamic>> get _filteredUsers {
    if (_filterRole == 'all') return _users;
    return _users.where((u) => u['role'] == _filterRole).toList();
  }

  Future<void> _toggleUserStatus(String userId, bool currentStatus) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'is_active': !currentStatus,
      });

      _loadUsers();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(currentStatus ? 'User deactivated' : 'User activated'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => AppNav.adminBack(context),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (val) => setState(() => _filterRole = val),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'all', child: Text('All Users')),
              const PopupMenuItem(value: 'tourist', child: Text('Tourists')),
              const PopupMenuItem(value: 'admin', child: Text('Admins')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUsers,
              child: _filteredUsers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.people_outline,
                              size: 64, color: AppTheme.grey400),
                          const SizedBox(height: AppTheme.spacing16),
                          Text('No users found',
                              style: AppTheme.h3
                                  .copyWith(color: AppTheme.grey600)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        final isActive =
                            user['is_active'] == true || user['is_active'] == 1;
                        final role = user['role'] ?? 'tourist';

                        return Card(
                          margin:
                              const EdgeInsets.only(bottom: AppTheme.spacing12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: role == 'admin'
                                  ? AppTheme.secondary.withValues(alpha: 0.2)
                                  : AppTheme.primary.withValues(alpha: 0.2),
                              child: Icon(
                                role == 'admin'
                                    ? Icons.admin_panel_settings
                                    : Icons.person,
                                color: role == 'admin'
                                    ? AppTheme.secondary
                                    : AppTheme.primary,
                              ),
                            ),
                            title: Text(
                              user['full_name'] ?? 'Unknown',
                              style: AppTheme.bodyMedium
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user['email'] ?? '',
                                    style: AppTheme.bodySmall),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: role == 'admin'
                                            ? AppTheme.secondary
                                                .withValues(alpha: 0.1)
                                            : AppTheme.primary
                                                .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        role.toUpperCase(),
                                        style: AppTheme.caption.copyWith(
                                          color: role == 'admin'
                                              ? AppTheme.secondary
                                              : AppTheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? AppTheme.success.withValues(alpha: 0.1)
                                            : AppTheme.error.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        isActive ? 'ACTIVE' : 'INACTIVE',
                                        style: AppTheme.caption.copyWith(
                                          color: isActive
                                              ? AppTheme.success
                                              : AppTheme.error,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (user['created_at'] != null)
                                  Text(
                                    'Joined: ${Formatter.date(user['created_at'] is Timestamp ? (user['created_at'] as Timestamp).toDate() : (user['created_at'] is String ? DateTime.tryParse(user['created_at']) ?? DateTime.now() : DateTime.now()))}',
                                    style: AppTheme.caption
                                        .copyWith(color: AppTheme.grey500),
                                  ),
                              ],
                            ),
                            isThreeLine: true,
                            trailing: PopupMenuButton<String>(
                                onSelected: (val) {
                                  if (val == 'toggle') {
                                    _toggleUserStatus(
                                        user['user_id']?.toString() ?? '', isActive);
                                  }
                                },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'toggle',
                                  child: Text(
                                      isActive ? 'Deactivate' : 'Activate'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
