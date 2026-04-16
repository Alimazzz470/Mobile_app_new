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
    return RosterShift(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      startTime: DateTime.tryParse(json['startTime']?.toString() ?? '') ??
          DateTime.now(),
      endTime: DateTime.tryParse(json['endTime']?.toString() ?? '') ??
          DateTime.now(),
      location: json['location']?.toString() ?? '',
      status: json['status']?.toString() ?? 'draft',
      notes: json['notes']?.toString(),
      vehicleName: json['vehicleName']?.toString(),
      timeTrackingId: json['timeTrackingId']?.toString(),
      isPublicHoliday: json['isPublicHoliday'] == true,
    );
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
