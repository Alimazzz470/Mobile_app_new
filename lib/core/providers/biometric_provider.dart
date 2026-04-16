import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/security_service.dart';

final biometricEnabledProvider = StateProvider<bool>((ref) => false);

final biometricAuthProvider = FutureProvider<bool>((ref) async {
  final securityService = ref.watch(securityServiceProvider);
  final isEnabled = ref.watch(biometricEnabledProvider);

  if (!isEnabled) return true;

  return await securityService.authenticateWithBiometrics(
    reason: 'Authenticate to access SparTrans Driver',
  );
});

class BiometricAuthWrapper extends ConsumerWidget {
  final Widget child;
  final Widget? onAuthFailed;

  const BiometricAuthWrapper({
    super.key,
    required this.child,
    this.onAuthFailed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(biometricAuthProvider);

    return authState.when(
      data: (isAuthenticated) {
        if (!isAuthenticated) {
          return onAuthFailed ?? _AuthFailedView();
        }
        return child;
      },
      loading: () => const _LoadingView(),
      error: (_, __) => child,
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _AuthFailedView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.fingerprint,
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'Authentication Required',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please authenticate to access the app',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
