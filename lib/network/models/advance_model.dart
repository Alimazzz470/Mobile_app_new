import '../../core/entities/advance.dart';
import '../../shared/pagination/model.dart';

class AdvanceListModel extends PaginatedResponse<AdvanceModel> {
  AdvanceListModel(Map<String, dynamic> json) : super(json: json);

  @override
  AdvanceModel parserFunction(Map<String, dynamic> json) =>
      AdvanceModel.fromJson(json);
}

class AdvanceModel extends Advance {
  const AdvanceModel(
      {required super.id,
      required super.createdAt,
      required super.updatedAt,
      required super.description,
      required super.amount,
      required super.date,
      required super.organizationId,
      required super.creatorName,
      required super.userName,
      required super.locked,
      required super.installmentPeriod,
      required super.completedInstallmentPeriod,
      required super.userId,
      required super.approved,
      required super.rejectReason,
      required super.urls});

  factory AdvanceModel.fromJson(Map<String, dynamic> json) {
    final urls = json['urls'];

    return AdvanceModel(
      id: _string(json['id']),
      createdAt: _date(json['createdAt']),
      description: _string(json['description']),
      amount: _double(json['amount']),
      date: _date(json['date']),
      organizationId: _string(json['organizationId']),
      creatorName: _string(json['creatorName']),
      userName: _string(json['userName']),
      locked: _bool(json['locked']),
      installmentPeriod: _string(json['installmentPeriod']),
      urls: _stringList(urls),
      completedInstallmentPeriod: _string(json['completedInstallmentPeriod']),
      userId: _string(json['userId']),
      approved: _nullableBool(json['approved']),
      rejectReason: json['rejectReason']?.toString(),
      updatedAt: _nullableDate(json['updatedAt']),
    );
  }
}

String _string(dynamic value) => value?.toString() ?? '';

double _double(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime _date(dynamic value) {
  return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
}

DateTime? _nullableDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

bool _bool(dynamic value) {
  if (value is bool) return value;
  return value?.toString().toLowerCase() == 'true';
}

bool? _nullableBool(dynamic value) {
  if (value == null || value is bool) return value as bool?;
  final normalized = value.toString().toLowerCase();
  if (normalized == 'true') return true;
  if (normalized == 'false') return false;
  return null;
}

List<String> _stringList(dynamic value) {
  return value is List
      ? value.map((e) => e.toString()).toList(growable: false)
      : const [];
}
