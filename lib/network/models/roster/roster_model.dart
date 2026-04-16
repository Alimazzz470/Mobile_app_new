class RosterShiftModel {
  final String id;
  final String userId;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final String location;
  final String status;
  final String? notes;
  final String? vehicleId;
  final String? vehicleName;
  final String? timeTrackingId;
  final DateTime? timeTrackingStartedAt;
  final bool isPublicHoliday;
  final bool isHalfDay;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RosterShiftModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.status,
    this.notes,
    this.vehicleId,
    this.vehicleName,
    this.timeTrackingId,
    this.timeTrackingStartedAt,
    this.isPublicHoliday = false,
    this.isHalfDay = false,
    this.createdAt,
    this.updatedAt,
  });

  factory RosterShiftModel.fromJson(Map<String, dynamic> json) {
    return RosterShiftModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      date: _parseDate(json['date']),
      startTime: _parseTime(json['startTime']),
      endTime: _parseTime(json['endTime']),
      location: json['location']?.toString() ?? '',
      status: json['status']?.toString() ?? 'draft',
      notes: json['notes']?.toString(),
      vehicleId: json['vehicleId']?.toString(),
      vehicleName: json['vehicleName']?.toString(),
      timeTrackingId: json['timeTrackingId']?.toString(),
      timeTrackingStartedAt: _parseDateTime(json['timeTrackingStartedAt']),
      isPublicHoliday:
          json['isPublicHoliday'] == true || json['isPublicHoliday'] == 'true',
      isHalfDay: json['isHalfDay'] == true || json['isHalfDay'] == 'true',
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  static DateTime _parseTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString()) ?? DateTime.now();
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'date': date.toIso8601String(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'location': location,
      'status': status,
      'notes': notes,
      'vehicleId': vehicleId,
      'vehicleName': vehicleName,
      'timeTrackingId': timeTrackingId,
      'isPublicHoliday': isPublicHoliday,
      'isHalfDay': isHalfDay,
    };
  }

  Duration get shiftDuration => endTime.difference(startTime);

  bool get isOngoing {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  bool get isUpcoming => DateTime.now().isBefore(startTime);

  bool get isPast => DateTime.now().isAfter(endTime);

  bool get hasTimeTracking =>
      timeTrackingId != null && timeTrackingId!.isNotEmpty;

  String get formattedTimeRange {
    final startHour = startTime.hour.toString().padLeft(2, '0');
    final startMin = startTime.minute.toString().padLeft(2, '0');
    final endHour = endTime.hour.toString().padLeft(2, '0');
    final endMin = endTime.minute.toString().padLeft(2, '0');
    return '$startHour:$startMin - $endHour:$endMin';
  }
}

class RosterTimeSlot {
  final String id;
  final String name;
  final DateTime startTime;
  final DateTime endTime;

  RosterTimeSlot({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
  });

  factory RosterTimeSlot.fromJson(Map<String, dynamic> json) {
    return RosterTimeSlot(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      startTime: DateTime.tryParse(json['startTime']?.toString() ?? '') ??
          DateTime.now(),
      endTime: DateTime.tryParse(json['endTime']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class RosterUserGroup {
  final String id;
  final String name;
  final int memberCount;

  RosterUserGroup({
    required this.id,
    required this.name,
    required this.memberCount,
  });

  factory RosterUserGroup.fromJson(Map<String, dynamic> json) {
    return RosterUserGroup(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      memberCount: json['memberCount'] as int? ?? 0,
    );
  }
}
