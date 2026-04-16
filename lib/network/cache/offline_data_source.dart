import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'offline_cache_service.dart';

class OfflineAwareRepository {
  final dynamic apiClient;
  final OfflineCacheService cacheService;
  final String cacheKey;
  final Duration cacheExpiry;

  OfflineAwareRepository({
    required this.apiClient,
    required this.cacheService,
    required this.cacheKey,
    this.cacheExpiry = const Duration(minutes: 30),
  });

  Future<T?> getData<T>({
    required Future<T?> Function() fetchFromApi,
    T Function(dynamic)? parser,
  }) async {
    final hasNetwork = await apiClient.connectivity();

    if (!hasNetwork) {
      final cached = await cacheService.get(cacheKey);
      if (cached != null && parser != null) {
        return parser(cached);
      }
      return null;
    }

    try {
      final data = await fetchFromApi();
      if (data != null) {
        await cacheService.cache(cacheKey, data, expiry: cacheExpiry);
      }
      return data;
    } catch (e) {
      final cached = await cacheService.get(cacheKey);
      if (cached != null && parser != null) {
        return parser(cached);
      }
      rethrow;
    }
  }

  Future<void> clearCache() async {
    await cacheService.invalidate(cacheKey);
  }
}

final offlineDataSourceProvider = Provider<OfflineCacheService>((ref) {
  return OfflineCacheService();
});

class OfflineAwareWidget extends ConsumerWidget {
  final Widget Function(dynamic data) dataBuilder;
  final Widget Function()? loadingBuilder;
  final Widget Function(Object error)? errorBuilder;
  final Widget Function()? offlineBuilder;
  final Future<void> Function()? onRefresh;

  const OfflineAwareWidget({
    super.key,
    required this.dataBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.offlineBuilder,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const SizedBox.shrink();
  }
}
