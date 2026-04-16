import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppException implements Exception {
  final String message;
  final String? userMessage;
  final bool isRetryable;

  const AppException({
    required this.message,
    this.userMessage,
    this.isRetryable = true,
  });

  @override
  String toString() => message;
}

final errorMessageProvider = StateProvider<String?>((ref) => null);

class ErrorHandler {
  static String getUserMessage(dynamic error) {
    if (error is AppException) {
      return error.userMessage ?? _getDefaultMessage(error.message);
    }

    final errorString = error.toString().toLowerCase();

    if (errorString.contains('socket') || errorString.contains('network')) {
      return 'Unable to connect. Please check your internet connection and try again.';
    }

    if (errorString.contains('timeout')) {
      return 'Request timed out. Please try again.';
    }

    if (errorString.contains('401') || errorString.contains('unauthorized')) {
      return 'Your session has expired. Please log in again.';
    }

    if (errorString.contains('403') || errorString.contains('forbidden')) {
      return 'You do not have permission to perform this action.';
    }

    if (errorString.contains('404') || errorString.contains('not found')) {
      return 'The requested resource was not found.';
    }

    if (errorString.contains('500') || errorString.contains('server')) {
      return 'Server error. Please try again later.';
    }

    if (errorString.contains('connection refused')) {
      return 'Unable to connect to server. Please try again.';
    }

    if (errorString.contains('cancel')) {
      return 'Request was cancelled.';
    }

    return 'Something went wrong. Please try again.';
  }

  static String _getDefaultMessage(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('network') || lower.contains('socket')) {
      return 'No internet connection. Please check your network and try again.';
    }
    if (lower.contains('timeout')) {
      return 'Request took too long. Please try again.';
    }
    if (lower.contains('permission')) {
      return 'Permission denied.';
    }
    if (lower.contains('not found') || lower.contains('null')) {
      return 'Data not found.';
    }
    return 'Something went wrong. Please try again.';
  }

  static bool isRetryable(dynamic error) {
    if (error is AppException) return error.isRetryable;

    final errorString = error.toString().toLowerCase();
    return errorString.contains('timeout') ||
        errorString.contains('network') ||
        errorString.contains('socket') ||
        errorString.contains('connection');
  }

  static void showErrorSnackBar(BuildContext context, dynamic error) {
    final message = getUserMessage(error);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: isRetryable(error)
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () {
                  // This should be handled by the caller
                },
              )
            : null,
      ),
    );
  }

  static Future<void> showErrorDialog(
    BuildContext context,
    dynamic error, {
    String? title,
    VoidCallback? onRetry,
    VoidCallback? onDismiss,
  }) async {
    final message = getUserMessage(error);
    final canRetry = onRetry != null || isRetryable(error);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title ?? 'Error'),
        content: Text(message),
        actions: [
          if (onDismiss != null || !canRetry)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onDismiss?.call();
              },
              child: const Text('OK'),
            ),
          if (canRetry && onRetry != null)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onRetry!();
              },
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}
