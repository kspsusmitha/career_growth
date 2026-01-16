import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';

class FirebaseDatabaseService {
  static final FirebaseDatabaseService instance = FirebaseDatabaseService._init();
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  FirebaseDatabaseService._init();

  // Users path
  DatabaseReference get _usersRef => _database.child('users');
  DatabaseReference get _credentialsRef => _database.child('credentials');

  // Encode email to be Firebase path-safe (replace invalid characters)
  // Firebase paths cannot contain: ".", "#", "$", "[", or "]"
  String _encodeEmail(String email) {
    return email
        .replaceAll('.', '_DOT_')
        .replaceAll('@', '_AT_')
        .replaceAll('#', '_HASH_')
        .replaceAll('\$', '_DOLLAR_')
        .replaceAll('[', '_LBRACK_')
        .replaceAll(']', '_RBRACK_')
        .toLowerCase();
  }

  // Admin credentials (predefined - not stored in database)
  static const String adminEmail = 'admin@careergrowth.com';
  static const String adminPassword = 'Admin@123'; // Should be hashed in production
  
  // Admin data branch in Firebase
  DatabaseReference get _adminDataRef => _database.child('admin');

  // User operations
  Future<void> createUser(UserModel user, String hashedPassword) async {
    try {
      // Save user data
      await _usersRef.child(user.id).set(user.toJson());
      
      // Save credentials separately (encode email for path)
      final encodedEmail = _encodeEmail(user.email.toLowerCase());
      await _credentialsRef.child(encodedEmail).set({
        'userId': user.id,
        'email': user.email.toLowerCase(), // Store original email in data
        'password': hashedPassword,
        'userType': user.userType.toString().split('.').last,
      });
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<UserModel?> getUserById(String userId) async {
    try {
      final snapshot = await _usersRef.child(userId).get();
      if (snapshot.exists && snapshot.value != null) {
        return UserModel.fromJson(
          Map<String, dynamic>.from(snapshot.value as Map),
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Future<UserModel?> getUserByEmail(String email) async {
    try {
      final normalizedEmail = email.toLowerCase();
      final encodedEmail = _encodeEmail(normalizedEmail);
      
      // Check credentials first
      final credSnapshot = await _credentialsRef.child(encodedEmail).get();
      if (!credSnapshot.exists || credSnapshot.value == null) {
        return null;
      }

      final credData = Map<String, dynamic>.from(credSnapshot.value as Map);
      final userId = credData['userId'] as String;

      // Get user data
      return await getUserById(userId);
    } catch (e) {
      throw Exception('Failed to get user by email: $e');
    }
  }

  Future<String?> getUserPassword(String email) async {
    try {
      final normalizedEmail = email.toLowerCase();
      final encodedEmail = _encodeEmail(normalizedEmail);
      final snapshot = await _credentialsRef.child(encodedEmail).get();
      
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        return data['password'] as String?;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user password: $e');
    }
  }

  Future<UserType?> getUserType(String email) async {
    try {
      final normalizedEmail = email.toLowerCase();
      final encodedEmail = _encodeEmail(normalizedEmail);
      final snapshot = await _credentialsRef.child(encodedEmail).get();
      
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        final userTypeStr = data['userType'] as String?;
        return userTypeStr == 'admin' ? UserType.admin : UserType.normal;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user type: $e');
    }
  }

  Future<bool> userExists(String email) async {
    try {
      final normalizedEmail = email.toLowerCase();
      final encodedEmail = _encodeEmail(normalizedEmail);
      final snapshot = await _credentialsRef.child(encodedEmail).get();
      return snapshot.exists;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await _usersRef.child(user.id).update(user.toJson());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<void> updateUserLastLogin(String userId, DateTime lastLogin) async {
    try {
      await _usersRef.child(userId).update({
        'lastLoginAt': lastLogin.toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update last login: $e');
    }
  }

  // Check admin credentials (hardcoded - not stored in database)
  Future<bool> verifyAdminCredentials(String email, String password) async {
    final normalizedEmail = email.toLowerCase();
    if (normalizedEmail != adminEmail.toLowerCase()) {
      return false;
    }
    
    // Direct password comparison (no database lookup needed)
    return password == adminPassword;
  }
  
  // Get admin user model for session (not stored in users table)
  UserModel getAdminUserModel() {
    return UserModel(
      id: 'admin',
      email: adminEmail,
      name: 'System Admin',
      createdAt: DateTime.now(),
      userType: UserType.admin,
      isOnboarded: true,
    );
  }

  // Initialize admin data branch in Firebase (admin credentials not stored)
  Future<void> initializeAdmin() async {
    try {
      // Check if admin data branch exists
      final snapshot = await _adminDataRef.get();
      
      if (!snapshot.exists) {
        // Initialize admin data structure
        await _adminDataRef.set({
          'settings': {
            'appVersion': '1.0.0',
            'maintenanceMode': false,
            'lastUpdated': DateTime.now().toIso8601String(),
          },
          'statistics': {
            'totalUsers': 0,
            'totalAdmins': 0,
            'lastCalculated': DateTime.now().toIso8601String(),
          },
          'notifications': {},
          'reports': {},
        });
        print('Admin data branch initialized');
      } else {
        print('Admin data branch already exists');
      }
    } catch (e) {
      print('Error initializing admin data: $e');
      // Don't throw - allow app to continue even if admin init fails
    }
  }
  
  // Admin data operations
  Future<void> updateAdminSettings(Map<String, dynamic> settings) async {
    try {
      await _adminDataRef.child('settings').update(settings);
    } catch (e) {
      throw Exception('Failed to update admin settings: $e');
    }
  }
  
  Future<Map<String, dynamic>> getAdminSettings() async {
    try {
      final snapshot = await _adminDataRef.child('settings').get();
      if (snapshot.exists && snapshot.value != null) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }
      return {};
    } catch (e) {
      throw Exception('Failed to get admin settings: $e');
    }
  }
  
  Future<void> updateAdminStatistics(Map<String, dynamic> statistics) async {
    try {
      await _adminDataRef.child('statistics').update({
        ...statistics,
        'lastCalculated': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update admin statistics: $e');
    }
  }
  
  Future<Map<String, dynamic>> getAdminStatistics() async {
    try {
      final snapshot = await _adminDataRef.child('statistics').get();
      if (snapshot.exists && snapshot.value != null) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }
      return {};
    } catch (e) {
      throw Exception('Failed to get admin statistics: $e');
    }
  }
  
  Future<void> saveAdminNotification(Map<String, dynamic> notification) async {
    try {
      await _adminDataRef.child('notifications').push().set({
        ...notification,
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to save admin notification: $e');
    }
  }
  
  Future<List<Map<String, dynamic>>> getAdminNotifications() async {
    try {
      final snapshot = await _adminDataRef.child('notifications').get();
      if (!snapshot.exists || snapshot.value == null) {
        return [];
      }
      
      final notificationsMap = Map<String, dynamic>.from(snapshot.value as Map);
      return notificationsMap.values
          .map((n) => Map<String, dynamic>.from(n as Map))
          .toList();
    } catch (e) {
      throw Exception('Failed to get admin notifications: $e');
    }
  }


  // Get all users (for admin)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _usersRef.get();
      if (!snapshot.exists || snapshot.value == null) {
        return [];
      }

      final usersMap = Map<String, dynamic>.from(snapshot.value as Map);
      return usersMap.values.map((userData) {
        return UserModel.fromJson(Map<String, dynamic>.from(userData as Map));
      }).toList();
    } catch (e) {
      throw Exception('Failed to get all users: $e');
    }
  }


  // Career paths operations
  Future<void> saveCareerPath(String userId, Map<String, dynamic> careerPath) async {
    try {
      await _database.child('careerPaths').child(userId).push().set(careerPath);
    } catch (e) {
      throw Exception('Failed to save career path: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getCareerPaths(String userId) async {
    try {
      final snapshot = await _database.child('careerPaths').child(userId).get();
      if (!snapshot.exists || snapshot.value == null) {
        return [];
      }

      final pathsMap = Map<String, dynamic>.from(snapshot.value as Map);
      return pathsMap.values
          .map((path) => Map<String, dynamic>.from(path as Map))
          .toList();
    } catch (e) {
      throw Exception('Failed to get career paths: $e');
    }
  }

  // Milestones operations
  Future<void> saveMilestone(String userId, Map<String, dynamic> milestone) async {
    try {
      await _database.child('milestones').child(userId).push().set(milestone);
    } catch (e) {
      throw Exception('Failed to save milestone: $e');
    }
  }

  // Chat messages operations
  Future<void> saveChatMessage(String userId, Map<String, dynamic> message) async {
    try {
      await _database.child('chatMessages').child(userId).push().set(message);
    } catch (e) {
      throw Exception('Failed to save chat message: $e');
    }
  }

  // Skill gaps operations
  Future<void> saveSkillGaps(String userId, List<Map<String, dynamic>> skillGaps) async {
    try {
      await _database.child('skillGaps').child(userId).set(skillGaps);
    } catch (e) {
      throw Exception('Failed to save skill gaps: $e');
    }
  }
}
