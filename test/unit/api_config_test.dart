import 'package:flutter_test/flutter_test.dart';
import 'package:taxiapp_mobile/core/dto/query_params.dart';
import 'package:taxiapp_mobile/network/api_config.dart';

void main() {
  group('AppEnvironment', () {
    test('defaults to production', () {
      // Since APP_ENVIRONMENT dart-define is not set in tests,
      // it defaults to 'production'
      expect(currentEnvironment, equals(AppEnvironment.production));
    });
  });

  group('ApiConfig', () {
    test('login endpoint is correct', () {
      expect(ApiConfig.login, '/auth/login');
    });

    test('refresh token endpoint is correct', () {
      expect(ApiConfig.refreshToken, '/auth/refresh');
    });

    test('logout endpoint is correct', () {
      expect(ApiConfig.logout, '/auth/logout');
    });

    test('me endpoint is correct', () {
      expect(ApiConfig.me, '/auth/me');
    });

    test('getLeaves generates correct URL with query params', () {
      final url = ApiConfig.getLeaves(params: QueryParams(page: 1, limit: 10));
      expect(url, contains('/leaves'));
      expect(url, contains('page=1'));
      expect(url, contains('limit=10'));
    });

    test('timeTrackingSignature generates correct URL', () {
      final url = ApiConfig.timeTrackingSignature('test-id-123');
      expect(url, '/timeTrackings/time-tracking-signature/test-id-123');
    });

    test('requestVehicle generates correct URL', () {
      final url = ApiConfig.requestVehicle('vehicle-456');
      expect(url, '/vehicles/assign-for-user/vehicle-456');
    });

    test('returnVehicle generates correct URL', () {
      final url = ApiConfig.returnVehicle('vehicle-789');
      expect(url, '/vehicles/return-for-user/vehicle-789');
    });
  });

  group('createUrl', () {
    test('creates URL without query params', () {
      final url = createUrl(path: '/api/test');
      expect(url, '/api/test');
    });

    test('creates URL with query params', () {
      final url = createUrl(
        path: '/api/test',
        queryParameters: {'page': 1, 'limit': 20},
      );
      expect(url, contains('/api/test'));
      expect(url, contains('page=1'));
      expect(url, contains('limit=20'));
    });

    test('removes null query params', () {
      final url = createUrl(
        path: '/api/test',
        queryParameters: {'page': 1, 'filter': null},
      );
      expect(url, contains('page=1'));
      expect(url, isNot(contains('filter')));
    });
  });
}
