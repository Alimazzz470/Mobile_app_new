abstract class RosterShift {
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

  const RosterShift({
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
    final start = _formatTime(startTime);
    final end = _formatTime(endTime);
    return '$start - $end';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
