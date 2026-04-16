bool isEmailValid(String email) {
  if (email.isEmpty) return false;
  final emailRegex = RegExp(
    r'^[a-zA-Z0-9!#$%&*+/=?^_`{|}~-]+(\.[a-zA-Z0-9!#$%&*+/=?^_`{|}~-]+)*@[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])(\.[a-zA-Z]{2,})+$',
    caseSensitive: false,
  );
  return emailRegex.hasMatch(email);
}

const int _minPasswordLength = 8;

bool isPasswordValid(String password) {
  if (password.isEmpty) return false;
  if (password.length < _minPasswordLength) return false;
  return true;
}

String? getPasswordValidationError(String? password) {
  if (password == null || password.isEmpty) return null;
  if (password.length < _minPasswordLength) {
    return 'Password must be at least $_minPasswordLength characters';
  }
  return null;
}
