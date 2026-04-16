class ExceptionModel {
  final int statusCode;
  final String message;
  final String error;

  const ExceptionModel({
    required this.statusCode,
    required this.message,
    required this.error,
  });

  factory ExceptionModel.fromJson(dynamic json) {
    final data = json is Map<String, dynamic>
        ? json
        : json is Map
            ? Map<String, dynamic>.from(json)
            : <String, dynamic>{};
    final message = data['message'];

    return ExceptionModel(
      statusCode: data['statusCode'] is int
          ? data['statusCode'] as int
          : int.tryParse(data['statusCode']?.toString() ?? '') ?? 0,
      message: message is List
          ? message.map((e) => e.toString()).join(', ')
          : message?.toString() ?? 'error.unknown',
      error: data['error']?.toString() ?? '',
    );
  }
}
