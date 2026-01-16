import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user_model.dart';
import 'local_storage_service.dart';
import 'firebase_database_service.dart';

class AuthService {
  final LocalStorageService _storage = LocalStorageService();
  final FirebaseDatabaseService _firebaseDB = FirebaseDatabaseService.instance;

  Future<UserModel?> getCurrentUser() async {
    // Try to get from local storage first
    final userJson = await _storage.getString('current_user');
    if (userJson != null) {
      try {
        return UserModel.fromJson(jsonDecode(userJson));
      } catch (e) {
        // If parsing fails, clear and fetch from Firebase
        await _storage.remove('current_user');
      }
    }

    // Try to get from Firebase using stored user ID
    final userId = await _storage.getString('current_user_id');
    if (userId != null) {
      try {
        final user = await _firebaseDB.getUserById(userId);
        if (user != null) {
          await _setCurrentUser(user);
          return user;
        }
      } catch (e) {
        // Handle error
      }
    }

    return null;
  }

  Future<bool> isLoggedIn() async {
    final user = await getCurrentUser();
    return user != null;
  }

  Future<UserModel> register({
    required String email,
    required String password,
    String? name,
    String? phoneNumber,
  }) async {
    // Normalize email to lowercase
    final normalizedEmail = email.trim().toLowerCase();

    // Check if user already exists in Firebase
    final exists = await _firebaseDB.userExists(normalizedEmail);
    if (exists) {
      throw Exception('User with this email already exists');
    }

    // Create new user
    final userId = _generateUserId();
    final hashedPassword = _hashPassword(password);

    final user = UserModel(
      id: userId,
      email: normalizedEmail,
      name: name,
      phoneNumber: phoneNumber,
      createdAt: DateTime.now(),
      isOnboarded: false,
      userType: UserType.normal,
    );

    // Save user to Firebase Realtime Database
    await _firebaseDB.createUser(user, hashedPassword);
    await _setCurrentUser(user);

    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    // Normalize email to lowercase
    final normalizedEmail = email.trim().toLowerCase();

    // Check if admin login (credentials not stored in database)
    final isAdmin = await _firebaseDB.verifyAdminCredentials(
        normalizedEmail, password);
    if (isAdmin) {
      // Get admin user model (not from database)
      final adminUser = _firebaseDB.getAdminUserModel();
      final updatedAdmin = adminUser.copyWith(
        lastLoginAt: DateTime.now(),
      );
      // Store admin login time in admin data branch
      await _firebaseDB.updateAdminStatistics({
        'lastAdminLogin': DateTime.now().toIso8601String(),
      });
      await _setCurrentUser(updatedAdmin);
      return updatedAdmin;
    }

    // Regular user login
    // Get user from Firebase
    final user = await _firebaseDB.getUserByEmail(normalizedEmail);
    if (user == null) {
      throw Exception('User not found. Please register first.');
    }

    // Verify credentials
    final hashedPassword = await _firebaseDB.getUserPassword(normalizedEmail);
    if (hashedPassword == null) {
      throw Exception('User credentials not found. Please register again.');
    }

    if (hashedPassword != _hashPassword(password)) {
      throw Exception('Invalid password. Please try again.');
    }

    // Update last login
    final updatedUser = user.copyWith(
      lastLoginAt: DateTime.now(),
    );

    await _firebaseDB.updateUser(updatedUser);
    await _setCurrentUser(updatedUser);

    return updatedUser;
  }

  Future<void> logout() async {
    await _storage.remove('current_user');
    await _storage.remove('current_user_id');
  }

  Future<void> updateUser(UserModel user) async {
    await _firebaseDB.updateUser(user);
    await _setCurrentUser(user);
  }

  Future<void> _setCurrentUser(UserModel user) async {
    await _storage.setString('current_user', jsonEncode(user.toJson()));
    await _storage.setString('current_user_id', user.id);
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  String _generateUserId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
