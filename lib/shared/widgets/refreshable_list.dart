import 'package:flutter/material.dart';

class RefreshableList extends StatelessWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Color? backgroundColor;
  final Color? refreshIndicatorColor;
  final double displacement;
  final double? cacheExtent;

  const RefreshableList({
    super.key,
    required this.child,
    required this.onRefresh,
    this.backgroundColor,
    this.refreshIndicatorColor,
    this.displacement = 40,
    this.cacheExtent,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      backgroundColor: backgroundColor ?? Colors.white,
      color: refreshIndicatorColor ?? Theme.of(context).primaryColor,
      displacement: displacement,
      child: child,
    );
  }
}

class PullToRefreshContainer extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPull;

  const PullToRefreshContainer({
    super.key,
    required this.child,
    this.onPull,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 500));
        onPull?.call();
      },
      child: child,
    );
  }
}

class RefreshableScrollView extends StatelessWidget {
  final List<Widget> children;
  final Future<void> Function() onRefresh;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const RefreshableScrollView({
    super.key,
    required this.children,
    required this.onRefresh,
    this.controller,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        controller: controller,
        padding: padding,
        shrinkWrap: shrinkWrap,
        physics: physics,
        children: children,
      ),
    );
  }
}

class RefreshableGridView extends StatelessWidget {
  final List<Widget> children;
  final Future<void> Function() onRefresh;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final int crossAxisCount;
  final double childAspectRatio;
  final double crossAxisSpacing;
  final double mainAxisSpacing;

  const RefreshableGridView({
    super.key,
    required this.children,
    required this.onRefresh,
    this.controller,
    this.padding,
    this.shrinkWrap = false,
    this.physics,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1.0,
    this.crossAxisSpacing = 8,
    this.mainAxisSpacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: GridView(
        controller: controller,
        padding: padding,
        shrinkWrap: shrinkWrap,
        physics: physics,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio,
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
        ),
        children: children,
      ),
    );
  }
}
