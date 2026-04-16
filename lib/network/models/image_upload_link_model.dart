import '../../core/entities/image_upload_link.dart';

class ImageUploadLinkModel extends ImageUploadLink {
  const ImageUploadLinkModel._({
    required super.confirmationId,
    required super.uri,
    required super.carInspection,
  });

  factory ImageUploadLinkModel.fromJson(Map<String, dynamic> data) {
    final imageUrl = data["imageUrl"];

    return ImageUploadLinkModel._(
      confirmationId: data["confirmationId"]?.toString() ?? '',
      uri: imageUrl is List
          ? imageUrl.map((e) => e.toString()).toList(growable: false)
          : [],
      carInspection: imageUrl is Map
          ? CarInspectionModel.fromJson(Map<String, dynamic>.from(imageUrl))
          : CarInspectionModel.empty(),
    );
  }
}

class CarInspectionModel extends CarInspection {
  const CarInspectionModel({
    required super.front,
    required super.back,
    required super.left,
    required super.right,
  });

  factory CarInspectionModel.fromJson(Map<String, dynamic> data) {
    return CarInspectionModel(
      front: data["front"]?.toString() ?? '',
      back: data["back"]?.toString() ?? '',
      left: data["left"]?.toString() ?? '',
      right: data["right"]?.toString() ?? '',
    );
  }

  factory CarInspectionModel.empty() {
    return const CarInspectionModel(
      front: '',
      back: '',
      left: '',
      right: '',
    );
  }
}
