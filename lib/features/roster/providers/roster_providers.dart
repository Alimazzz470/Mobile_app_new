import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:taxiapp_mobile/network/data_sources/roster_data_source.dart';
import 'package:taxiapp_mobile/network/models/roster_model.dart';
import 'package:taxiapp_mobile/network/network.dart';

final rosterDataSourceProvider = Provider<RosterDataSource>((ref) {
  return RosterDataSource(ref.watch(apiClient));
});

final rosterScheduleProvider =
    FutureProvider.autoDispose<List<RosterShift>>((ref) async {
  final dataSource = ref.watch(rosterDataSourceProvider);
  final now = DateTime.now();
  final from = now.subtract(const Duration(days: 7));
  final to = now.add(const Duration(days: 30));
  return dataSource.getMySchedule(fromDate: from, toDate: to);
});

final selectedShiftProvider =
    FutureProvider.family<RosterShift?, String>((ref, id) async {
  final dataSource = ref.watch(rosterDataSourceProvider);
  return dataSource.getShiftDetail(id);
});
