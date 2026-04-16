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
    try {
      final res = await _apiClient.get(
        ApiConfig.getMyRoster(
            params: QueryParams(
          fromDate: fromDate.toIso8601String(),
          toDate: toDate.toIso8601String(),
        )),
      );

      if (res?.data is Map && res?.data['data'] is List) {
        final list = res!.data['data'] as List;
        return list
            .map((e) => RosterShift.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<RosterShift?> getShiftDetail(String shiftId) async {
    try {
      final res = await _apiClient.get(ApiConfig.getRosterShiftDetail(shiftId));
      if (res?.data is Map) {
        return RosterShift.fromJson(res!.data as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
