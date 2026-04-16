import 'package:flutter_test/flutter_test.dart';
import 'package:taxiapp_mobile/network/models/user_model.dart';
import 'package:taxiapp_mobile/network/models/token_model.dart';

void main() {
  group('UserModel', () {
    test('fromJson handles null values gracefully', () {
      final json = <String, dynamic>{};
      final user = UserModel.fromJson(json);

      expect(user.id, '');
      expect(user.email, '');
      expect(user.firstName, '');
    });

    test('fromJson parses valid data', () {
      final json = {
        'id': '123',
        'firstName': 'John',
        'lastName': 'Doe',
        'email': 'john@example.com',
        'avatar': 'avatar.png',
        'organizationId': 'org1',
        'organizationName': 'SparTrans',
        'isSubUser': false,
        'domain': 'spartrans.com',
        'locationId': 'loc1',
        'locationName': 'Berlin',
        'roles': [],
        'permissions': ['view'],
        'departmentId': 'dept1',
        'organizationLogo': 'logo.png',
        'createdAt': '2024-01-01T00:00:00Z',
        'updatedAt': '2024-01-01T00:00:00Z',
        'fcmToken': 'token123',
      };
      final user = UserModel.fromJson(json);

      expect(user.id, '123');
      expect(user.firstName, 'John');
      expect(user.email, 'john@example.com');
    });
  });

  group('TokenModel', () {
    test('fromJson handles null values gracefully', () {
      final json = <String, dynamic>{};
      final token = TokenModel.fromJson(json);

      expect(token.accessToken, '');
      expect(token.refreshToken, '');
      expect(token.expiresIn, 3600);
    });

    test('fromJson parses valid data', () {
      final json = {
        'accessToken': 'access_token',
        'refreshToken': 'refresh_token',
        'expiresIn': 1800,
        'refreshExpiresIn': 7200,
        'created': '2024-01-01T00:00:00Z',
      };
      final token = TokenModel.fromJson(json);

      expect(token.accessToken, 'access_token');
      expect(token.refreshToken, 'refresh_token');
      expect(token.expiresIn, 1800);
    });

    test('toJson serializes correctly', () {
      final token = TokenModel.fromJson({
        'accessToken': 'access_token',
        'refreshToken': 'refresh_token',
        'expiresIn': 1800,
        'refreshExpiresIn': 7200,
        'created': '2024-01-01T00:00:00Z',
      });
      final json = token.toJson;

      expect(json['accessToken'], 'access_token');
      expect(json['refreshToken'], 'refresh_token');
    });
  });
}
