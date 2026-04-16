import '../../../core/entities/time_tracking/driver_logs.dart';
import '../../../shared/pagination/model.dart';

class DriverLogListModel extends PaginatedResponse<DriverLogsModel> {
  DriverLogListModel(Map<String, dynamic> json) : super(json: json);

  @override
  DriverLogsModel parserFunction(Map<String, dynamic> json) => DriverLogsModel.fromJson(json);
}

class DriverLogsModel extends DriverLog {
  const DriverLogsModel({
    required super.id,
    required super.endKm,
    required super.startKm,
    required super.startTime,
    required super.endTime,
    required super.breaks,
    required super.breaksTime,
    required super.workedTime,
  });

  factory DriverLogsModel.fromJson(Map<String, dynamic> data) {
    final breaks = data['breaks'];

    return DriverLogsModel(
      id: data['id']?.toString() ?? '',
      endKm: data['endKm']?.toString() ?? '0',
      startKm: data['startKm']?.toString() ?? '0',
      startTime: _tryLocalDate(data['startTime']),
      endTime: _tryLocalDate(data['endTime']),
      breaks: breaks is List
          ? breaks
              .whereType<Map>()
              .map((e) => BreakModel.fromJson(Map<String, dynamic>.from(e)))
              .toList(growable: false)
          : const [],
      breaksTime: data['breaksTime']?.toString() ?? "00h 00m",
      workedTime: data['workedTime']?.toString() ?? "00h 00m",
    );
  }
}

class BreakModel extends Break {
  const BreakModel({
    required super.id,
    required super.breakEnded,
    required super.breakStarted,
  });

  factory BreakModel.fromJson(Map<String, dynamic> data) {
    return BreakModel(
      id: data['id']?.toString() ?? '',
      breakEnded: _tryLocalDate(data['breakEnded']),
      breakStarted: _tryLocalDate(data['breakStarted']),
    );
  }
}

DateTime? _tryLocalDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString())?.toLocal();
}
