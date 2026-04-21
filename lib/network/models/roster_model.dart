class RosterShift {
  final String id;
  final String userId;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final String location;
  final String status;
  final String? notes;
  final String? vehicleName;
  final String? timeTrackingId;
  final bool isPublicHoliday;

  RosterShift({
    required this.id,
    required this.userId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.status,
    this.notes,
    this.vehicleName,
    this.timeTrackingId,
    this.isPublicHoliday = false,
  });

  factory RosterShift.fromJson(Map<String, dynamic> json) {
    final dutyPlan = _asMap(json['dutyPlan']);
    final user = _asMap(json['user']);
    final userLocation = _asMap(user?['location']);
    final startTime = _parseDateTime(
      json['startTime'] ?? json['startDate'] ?? dutyPlan?['startDateTime'],
    );
    final endTime = _parseDateTime(
      json['endTime'] ?? json['endDate'] ?? dutyPlan?['endDateTime'],
      fallback: startTime,
    );

    return RosterShift(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      date: _parseDateTime(
        json['date'] ?? json['startDate'] ?? dutyPlan?['startDateTime'],
        fallback: startTime,
      ),
      startTime: startTime,
      endTime: endTime,
      location: _firstString([
        json['location'],
        json['locationName'],
        userLocation?['name'],
        user?['locationName'],
      ], fallback: 'Location not assigned'),
      status: _firstString([
        json['status'],
        json['type'],
      ], fallback: 'scheduled'),
      notes: _stringOrNull(json['notes'] ?? dutyPlan?['description']),
      vehicleName: json['vehicleName']?.toString(),
      timeTrackingId: _stringOrNull(
        json['timeTrackingId'] ?? dutyPlan?['timeTrackingId'],
      ),
      isPublicHoliday: _parseBool(json['isPublicHoliday']),
    );
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }

    return null;
  }

  static DateTime _parseDateTime(dynamic value, {DateTime? fallback}) {
    if (value is DateTime) {
      return value;
    }

    if (value != null) {
      final parsed = DateTime.tryParse(value.toString());

      if (parsed != null) {
        return parsed;
      }
    }

    return fallback ?? DateTime.now();
  }

  static String _firstString(List<dynamic> values, {required String fallback}) {
    for (final value in values) {
      final text = _stringOrNull(value);

      if (text != null) {
        return text;
      }
    }

    return fallback;
  }

  static String? _stringOrNull(dynamic value) {
    final text = value?.toString().trim();

    if (text == null || text.isEmpty || text == 'null') {
      return null;
    }

    return text;
  }

  static bool _parseBool(dynamic value) {
    return value == true || value?.toString().toLowerCase() == 'true';
  }

  String get timeRange {
    final s =
        '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    final e =
        '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
    return '$s - $e';
  }

  bool get isOngoing {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  bool get isUpcoming => DateTime.now().isBefore(startTime);
}
