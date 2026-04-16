import '../../core/entities/penalty.dart';
import '../../shared/pagination/model.dart';

class PenaltyListModel extends PaginatedResponse<PenaltyModal> {
  PenaltyListModel(Map<String, dynamic> json) : super(json: json);

  @override
  PenaltyModal parserFunction(Map<String, dynamic> json) =>
      PenaltyModal.fromJson(json);
}

class PenaltyModal extends Penalty {
  const PenaltyModal({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required super.description,
    required super.amount,
    required super.organizationId,
    required super.creatorName,
    required super.userName,
    required super.locked,
    required super.userId,
    required super.type,
    required super.typeId,
    required super.urls,
    required super.vehicleId,
    required super.subject,
    required super.referenceNumber,
    required super.paymentDate,
    required super.penaltyDate,
  });

  factory PenaltyModal.fromJson(Map<String, dynamic> json) {
    final urls = json['urls'];

    return PenaltyModal(
      id: _string(json['id']),
      createdAt: _date(json['createdAt']),
      description: _string(json['description']),
      amount: _double(json['amount']),
      organizationId: _string(json['organizationId']),
      creatorName: _string(json['creatorName']),
      userName: _string(json['userName']),
      locked: _bool(json['locked']),
      userId: _string(json['userId']),
      type: _string(json['type']),
      typeId: _string(json['typeId']),
      urls: _stringList(urls),
      vehicleId: json['vehicleId']?.toString(),
      subject: _string(json['subject']),
      referenceNumber: json['referenceNumber']?.toString(),
      paymentDate: _nullableDate(json['paymentDate']),
      penaltyDate: _date(json['penaltyDate']),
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

List<String> _stringList(dynamic value) {
  return value is List
      ? value.map((e) => e.toString()).toList(growable: false)
      : const [];
}
