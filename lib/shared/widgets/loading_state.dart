import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'skeleton_loader.dart';

enum LoadingState { initial, loading, loaded, error, empty }

class LoadingStateWidget<T> extends StatelessWidget {
  final AsyncValue<T> asyncValue;
  final Widget Function(T data) dataBuilder;
  final Widget Function()? loadingBuilder;
  final Widget Function(Object error, VoidCallback? retry)? errorBuilder;
  final Widget Function()? emptyBuilder;
  final Widget Function()? shimmerBuilder;

  const LoadingStateWidget({
    super.key,
    required this.asyncValue,
    required this.dataBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.emptyBuilder,
    this.shimmerBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      data: (data) {
        if (data is List && data.isEmpty && emptyBuilder != null) {
          return emptyBuilder!();
        }
        return dataBuilder(data);
      },
      loading: () {
        if (shimmerBuilder != null) {
          return shimmerBuilder!();
        }
        if (loadingBuilder != null) {
          return loadingBuilder!();
        }
        return const Center(child: CircularProgressIndicator());
      },
      error: (error, stack) {
        if (errorBuilder != null) {
          return errorBuilder!(error, null);
        }
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
            ],
          ),
        );
      },
    );
  }
}

class LoadingStateWidgetWithRetry<T> extends StatelessWidget {
  final AsyncValue<T> asyncValue;
  final Widget Function(T data) dataBuilder;
  final Widget Function()? loadingBuilder;
  final Widget Function(Object error, VoidCallback retry)? errorBuilder;
  final Widget Function()? emptyBuilder;
  final Future<void> Function() onRetry;

  const LoadingStateWidgetWithRetry({
    super.key,
    required this.asyncValue,
    required this.dataBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.emptyBuilder,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      data: (data) {
        if (data is List && data.isEmpty && emptyBuilder != null) {
          return emptyBuilder!();
        }
        return dataBuilder(data);
      },
      loading: () {
        if (loadingBuilder != null) {
          return loadingBuilder!();
        }
        return const Center(child: CircularProgressIndicator());
      },
      error: (error, stack) {
        if (errorBuilder != null) {
          return errorBuilder!(error, onRetry);
        }
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ShimmerLoadingList extends StatelessWidget {
  final int itemCount;

  const ShimmerLoadingList({
    super.key,
    this.itemCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    return const SkeletonList(itemCount: 5);
  }
}

class ShimmerLoadingCard extends StatelessWidget {
  const ShimmerLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonCard();
  }
}
