import '../../../core/entities/leaves/leave_type.dart';

class LeaveTypeModel extends LeaveType {
  const LeaveTypeModel._({
    required super.type,
    required super.availableDays,
    required super.appliedDays,
  });

  factory LeaveTypeModel.fromJson(Map<String, dynamic> data) {
    final leaveType = data['leaveType'];

    return LeaveTypeModel._(
      type: leaveType is Map
          ? TypeModel.fromJson(Map<String, dynamic>.from(leaveType))
          : TypeModel.empty(),
      availableDays: _toNullableInt(data['availableDays']),
      appliedDays: _toNullableInt(data['appliedDays']),
    );
  }
}

class TypeModel extends Type {
  const TypeModel._({
    required super.id,
    required super.name,
    required super.predefinedLeaveType,
    required super.availableDays,
  });

  factory TypeModel.fromJson(Map<String, dynamic> data) {
    return TypeModel._(
      id: data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      predefinedLeaveType: data['predefinedLeaveType']?.toString(),
      availableDays: _toNullableInt(data['availableDays']),
    );
  }

  factory TypeModel.empty() {
    return const TypeModel._(
      id: '',
      name: '',
      predefinedLeaveType: null,
      availableDays: null,
    );
  }
}

int? _toNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
