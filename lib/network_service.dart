import 'dart:async';
import 'api_response.dart';
import 'exceptions.dart';
import 'user_account.dart';

class NetworkService {
  final int latencyMs;
  late final String baseUrl = _initBaseUrl();

  NetworkService({this.latencyMs = 400});

  String _initBaseUrl() => 'https://api.cloudservice.internal/v2';

  final Map<int, Map<String, dynamic>?> _mockDb = {
    // 101: Complete profile
    101: {
      'id': 101,
      'name': 'Aarav Sharma',
      'email': 'aarav.sharma@example.com',
      'bio': 'Senior Mobile & Cloud Architect',
      'contactNumber': '+91 91234 56789',
      'score': 4.95,
      'tags': ['Flutter', 'Dart', 'Async/Await', 'REST APIs'],
      'settings': {
        'theme': 'Dark Teal',
        'alerts': true,
      },
    },

    // 102: Partial profile with null fields
    102: {
      'id': 102,
      'name': 'Sneha Patel',
      'email': 'sneha.patel@example.com',
      'bio': null,
      'contactNumber': null,
      'score': null,
      'tags': null,
      'settings': null,
    },

    // 404: Missing resource
    404: null,
  };

  /// Raw async fetch simulating network delay
  Future<Map<String, dynamic>?> fetchRawAccount(int userId) async {
    await Future.delayed(Duration(milliseconds: latencyMs));

    if (userId == 500) {
      raiseNetworkError('500 Internal Server Error: Database cluster timeout.',
          statusCode: 500);
    }

    if (userId == 403) {
      raiseNetworkError('403 Forbidden: Invalid authorization token.',
          statusCode: 403);
    }

    if (!_mockDb.containsKey(userId)) {
      return null;
    }

    return _mockDb[userId];
  }

  /// High-level async method returning sealed `ApiResponse<UserAccount>`
  Future<ApiResponse<UserAccount>> fetchUserAccount(int userId) async {
    try {
      print('  -> [HTTP GET] Requesting: $baseUrl/accounts/$userId');
      Map<String, dynamic>? data = await fetchRawAccount(userId);

      if (data == null) {
        return ApiNotFound(
            message: 'Account with ID #$userId not found on server (404).');
      }

      UserAccount account = UserAccount.fromMap(data);
      return ApiSuccess(account, statusCode: 200);
    } on NetworkException catch (e) {
      return ApiFailure(e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiFailure('Unexpected network error: $e', statusCode: 520);
    }
  }

  /// Fetch batch items for generic processing demo
  Future<ApiResponse<List<Map<String, dynamic>>>> fetchServicesList() async {
    try {
      await Future.delayed(Duration(milliseconds: latencyMs));
      List<Map<String, dynamic>> services = [
        {'id': 'S-1', 'name': 'Cloud Hosting', 'rate': 120.0, 'active': true},
        {'id': 'S-2', 'name': 'Database Storage', 'rate': 85.50, 'active': true},
        {'id': 'S-3', 'name': 'AI Inference API', 'rate': 210.0, 'active': false},
        {'id': 'S-4', 'name': 'CDN Streaming', 'rate': 45.0, 'active': true},
      ];
      return ApiSuccess(services);
    } catch (e) {
      return ApiFailure('Failed to fetch services: $e');
    }
  }
}
