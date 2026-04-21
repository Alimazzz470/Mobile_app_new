import 'package:taxiapp_mobile/network/clients/api_client.dart';
import '../models/roster_model.dart';
import '../../core/dto/query_params.dart';
import '../api_config.dart';

class RosterDataSource {
  final ApiClient _apiClient;
  RosterDataSource(this._apiClient);

  Future<List<RosterShift>> getMySchedule({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    final res = await _apiClient.get(
      ApiConfig.getMyRoster(
        params: QueryParams(
          fromDate: _dateOnly(fromDate),
          toDate: _dateOnly(toDate),
          limit: 50,
        ),
      ),
    );

    return _extractList(
      res?.data,
    ).map((item) => RosterShift.fromJson(_asStringKeyMap(item))).toList();
  }

  Future<RosterShift?> getShiftDetail(String shiftId) async {
    final res = await _apiClient.get(ApiConfig.getRosterShiftDetail(shiftId));
    final payload = res?.data;
    final item = payload is Map && payload['data'] is Map
        ? payload['data']
        : payload;

    if (item is! Map) {
      return null;
    }

    return RosterShift.fromJson(_asStringKeyMap(item));
  }

  List<dynamic> _extractList(dynamic payload) {
    if (payload is List) {
      return payload;
    }

    if (payload is Map) {
      final data = payload['data'];

      if (data is List) {
        return data;
      }

      if (data is Map && data['data'] is List) {
        return data['data'] as List;
      }

      if (payload['items'] is List) {
        return payload['items'] as List;
      }
    }

    throw const FormatException(
      'Roster response did not contain a schedule list.',
    );
  }

  Map<String, dynamic> _asStringKeyMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }

    throw const FormatException('Roster item has an invalid format.');
  }

  String _dateOnly(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');

    return '${value.year}-$month-$day';
  }
}
