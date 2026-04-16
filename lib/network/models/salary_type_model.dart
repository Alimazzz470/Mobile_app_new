import '../../core/entities/salary_type.dart';

class SalaryTypeModel extends SalaryType {
  const SalaryTypeModel(
      {required super.type, required super.count, required super.amount});

  factory SalaryTypeModel.fromJson(Map<String, dynamic> json) {
    return SalaryTypeModel(
      type: json['type']?.toString() ?? '',
      count: _toInt(json['count']),
      amount: _toInt(json['amount']),
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
