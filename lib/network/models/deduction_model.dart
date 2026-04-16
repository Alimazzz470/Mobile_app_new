import '../../core/entities/deduction.dart';
import '../../shared/pagination/model.dart';

class DeductionListModel extends PaginatedResponse<DeductionModel> {
  DeductionListModel(Map<String, dynamic> json) : super(json: json);

  @override
  DeductionModel parserFunction(Map<String, dynamic> json) =>
      DeductionModel.fromJson(json);
}

class DeductionModel extends Deduction {
  const DeductionModel(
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
      required super.userId,
      required super.type,
      required super.typeId,
      required super.urls});

  factory DeductionModel.fromJson(Map<String, dynamic> json) {
    final urls = json['urls'];

    return DeductionModel(
      id: _string(json['id']),
      createdAt: _date(json['createdAt']),
      description: _string(json['description']),
      amount: _double(json['amount']),
      date: _date(json['date']),
      urls: _stringList(urls),
      organizationId: _string(json['organizationId']),
      creatorName: _string(json['creatorName']),
      userName: _string(json['userName']),
      locked: _bool(json['locked']),
      userId: _string(json['userId']),
      type: _string(json['type']),
      typeId: _string(json['typeId']),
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
