import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../services/firebase_database_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirebaseDatabaseService _firebaseDB = FirebaseDatabaseService.instance;
  List<UserModel> _allUsers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final users = await _firebaseDB.getAllUsers();
      setState(() {
        _allUsers = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading users: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authProvider =
                  Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              if (mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUsers,
              child: Column(
                children: [
                  _buildStatsCard(),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _allUsers.length,
                      itemBuilder: (context, index) {
                        return _buildUserCard(_allUsers[index]);
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsCard() {
    final totalUsers = _allUsers.length;
    final normalUsers =
        _allUsers.where((u) => u.userType == UserType.normal).length;
    final adminUsers =
        _allUsers.where((u) => u.userType == UserType.admin).length;
    final onboardedUsers =
        _allUsers.where((u) => u.isOnboarded).length;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem('Total Users', totalUsers.toString()),
                ),
                Expanded(
                  child: _buildStatItem('Normal Users', normalUsers.toString()),
                ),
                Expanded(
                  child: _buildStatItem('Admins', adminUsers.toString()),
                ),
                Expanded(
                  child: _buildStatItem('Onboarded', onboardedUsers.toString()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildUserCard(UserModel user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: user.userType == UserType.admin
              ? Colors.red
              : Theme.of(context).colorScheme.primary,
          child: Text(
            user.name?.isNotEmpty == true
                ? user.name![0].toUpperCase()
                : user.email[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(user.name ?? user.email),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            const SizedBox(height: 4),
            Row(
              children: [
                Chip(
                  label: Text(
                    user.userType == UserType.admin ? 'Admin' : 'User',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: user.userType == UserType.admin
                      ? Colors.red.withOpacity(0.2)
                      : Colors.blue.withOpacity(0.2),
                ),
                const SizedBox(width: 8),
                if (user.isOnboarded)
                  Chip(
                    label: const Text(
                      'Onboarded',
                      style: TextStyle(fontSize: 12),
                    ),
                    backgroundColor: Colors.green.withOpacity(0.2),
                  ),
              ],
            ),
          ],
        ),
        trailing: Text(
          'Joined: ${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}
