import '../../core/entities/token.dart';

class TokenModel extends Token {
  TokenModel._({
    required super.accessToken,
    required super.refreshToken,
    required super.expiresIn,
    required super.refreshExpiresIn,
    required super.created,
  });

  factory TokenModel.fromJson(Map<String, dynamic> data) {
    return TokenModel._(
      accessToken: data['accessToken']?.toString() ?? '',
      refreshToken: data['refreshToken']?.toString() ?? "",
      expiresIn: _toInt(data['expiresIn'], fallback: 3600),
      refreshExpiresIn: _toInt(data["refreshExpiresIn"], fallback: 3600),
      created: DateTime.tryParse(data['created']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> get toJson {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresIn': expiresIn,
      'refreshExpiresIn': refreshExpiresIn,
      'created': created.toIso8601String()
    };
  }
}

int _toInt(dynamic value, {required int fallback}) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
