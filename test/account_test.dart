import 'package:flutter_test/flutter_test.dart';
import 'package:assignmentss_2/api_response.dart';
import 'package:assignmentss_2/network_service.dart';
import 'package:assignmentss_2/user_account.dart';

void main() {
  group('UserAccount Model Tests', () {
    test('UserAccount fromMap parses complete profile correctly', () {
      final map = {
        'id': 101,
        'name': 'Aarav Sharma',
        'email': 'aarav@example.com',
        'bio': 'Developer',
        'score': 4.9,
        'tags': ['Dart', 'Flutter'],
        'settings': {'theme': 'Dark'},
      };

      final account = UserAccount.fromMap(map);
      expect(account.id, 101);
      expect(account.fullName, 'Aarav Sharma');
      expect(account.email, 'aarav@example.com');
      expect(account.bio, 'Developer');
      expect(account.score, 4.9);
      expect(account.tags?.length, 2);
    });

    test('UserAccount handles null and missing optional fields safely', () {
      final map = {
        'id': 102,
        'name': 'Sneha',
        'email': 'sneha@example.com',
      };

      final account = UserAccount.fromMap(map);
      expect(account.id, 102);
      expect(account.fullName, 'Sneha');
      expect(account.bio, isNull);
      expect(account.contactNumber, isNull);
      expect(account.score, isNull);
      expect(account.tags, isNull);
    });
  });

  group('NetworkService Tests', () {
    test('Fetches valid account successfully', () async {
      final service = NetworkService(latencyMs: 10);
      final response = await service.fetchUserAccount(101);

      expect(response, isA<ApiSuccess<UserAccount>>());
      if (response is ApiSuccess<UserAccount>) {
        expect(response.data.id, 101);
        expect(response.data.fullName, 'Aarav Sharma');
      }
    });

    test('Returns ApiNotFound for missing account (404)', () async {
      final service = NetworkService(latencyMs: 10);
      final response = await service.fetchUserAccount(404);

      expect(response, isA<ApiNotFound<UserAccount>>());
    });

    test('Handles 500 server error gracefully', () async {
      final service = NetworkService(latencyMs: 10);
      final response = await service.fetchUserAccount(500);

      expect(response, isA<ApiFailure<UserAccount>>());
    });
  });
}
