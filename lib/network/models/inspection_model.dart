import '../../core/entities/inspection.dart';

class InspectionModel extends Inspection {
  const InspectionModel({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required super.vehicleId,
    required super.organizationId,
    required super.lastUpdated,
    required super.completed,
    required super.urls,
    required super.kms,
    required super.is30Days,
  });

  factory InspectionModel.fromJson(Map<String, dynamic> json) {
    final urls = json['urls'];

    return InspectionModel(
      id: json['id']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString(),
      vehicleId: json['vehicleId']?.toString() ?? '',
      organizationId: json['organizationId']?.toString() ?? '',
      lastUpdated: json['lastUpdated'] == true,
      completed: json['completed'] == true,
      urls: urls is List ? urls.map((e) => e.toString()).toList() : null,
      kms: json['kms']?.toString() ?? '',
      is30Days: json['is30Days'] == true,
    );
  }
}
