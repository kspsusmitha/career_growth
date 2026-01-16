import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:convert';
import '../models/user_model.dart';
import 'local_storage_service.dart';
import 'auth_service.dart';

class SyncService {
  final LocalStorageService _storage = LocalStorageService();
  final AuthService _authService = AuthService();
  final Connectivity _connectivity = Connectivity();

  Future<bool> isOnline() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<void> syncData() async {
    if (!await isOnline()) {
      return; // Skip sync if offline
    }

    try {
      // Sync user data
      final user = await _authService.getCurrentUser();
      if (user != null) {
        await _syncUserData(user);
      }

      // Sync other data (career paths, milestones, etc.)
      await _syncCareerData();
    } catch (e) {
      // Handle sync errors
      print('Sync error: $e');
    }
  }

  Future<void> _syncUserData(UserModel user) async {
    // In a real app, this would sync with a backend API
    // For now, we'll just mark data as synced
    await _storage.setString('last_sync', DateTime.now().toIso8601String());
  }

  Future<void> _syncCareerData() async {
    // Sync career paths, milestones, etc.
    await _storage.setString('career_data_synced', DateTime.now().toIso8601String());
  }

  Future<void> queueForSync(String key, Map<String, dynamic> data) async {
    final queue = await getSyncQueue();
    queue[key] = data;
    await _storage.setString('sync_queue', jsonEncode(queue));
  }

  Future<Map<String, dynamic>> getSyncQueue() async {
    final queueJson = await _storage.getString('sync_queue') ?? '{}';
    return Map<String, dynamic>.from(jsonDecode(queueJson));
  }

  Future<void> clearSyncQueue() async {
    await _storage.remove('sync_queue');
  }
}

