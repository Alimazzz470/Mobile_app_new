import '../../../core/entities/leaves/leave.dart';
import '../../../shared/pagination/model.dart';
import 'leave_type_model.dart';

class LeaveListModel extends PaginatedResponse<LeaveModel> {
  LeaveListModel(Map<String, dynamic> json) : super(json: json);

  @override
  LeaveModel parserFunction(Map<String, dynamic> json) => LeaveModel.fromJson(json);
}

class LeaveModel extends Leave {
  const LeaveModel._({
    required super.id,
    required super.startDate,
    required super.endDate,
    required super.description,
    required super.approved,
    required super.rejectReason,
    required super.type,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> data) {
    final leaveType = data['leaveType'];

    return LeaveModel._(
      id: data['id']?.toString() ?? '',
      startDate: _tryDate(data['startDate']),
      endDate: _tryNullableDate(data['endDate']),
      description: data['description']?.toString() ?? '',
      approved: _toNullableBool(data['approved']),
      rejectReason: data['rejectReason']?.toString(),
      type: leaveType is Map
          ? TypeModel.fromJson(Map<String, dynamic>.from(leaveType))
          : TypeModel.empty(),
    );
  }
}

DateTime _tryDate(dynamic value) {
  return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
}

DateTime? _tryNullableDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

bool? _toNullableBool(dynamic value) {
  if (value == null || value is bool) return value as bool?;
  final normalized = value.toString().toLowerCase();
  if (normalized == 'true') return true;
  if (normalized == 'false') return false;
  return null;
}
