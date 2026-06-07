import 'package:flutter/material.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Loading Widget
// ─────────────────────────────────────────────────────────────────────────────

class LoadingWidget extends StatefulWidget {
  const LoadingWidget({super.key});

  @override
  State<LoadingWidget> createState() => _LoadingWidgetState();
}

class _LoadingWidgetState extends State<LoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(
      begin: -1,
      end: 2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (_, __) => _ShimmerCard(animation: _animation),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shimmer Card
// ─────────────────────────────────────────────────────────────────────────────

class _ShimmerCard extends StatelessWidget {
  final Animation<double> animation;

  const _ShimmerCard({required this.animation});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorsFrave.surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.08),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ShimmerBox(
            animation: animation,
            height: 200,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  animation: animation,
                  width: double.infinity,
                  height: 20,
                ),
                const SizedBox(height: 12),
                _ShimmerBox(animation: animation, width: 250, height: 16),
                const SizedBox(height: 8),
                _ShimmerBox(animation: animation, width: 200, height: 16),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _ShimmerBox(
                      animation: animation,
                      width: 100,
                      height: 32,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    const Spacer(),
                    _ShimmerBox(
                      animation: animation,
                      width: 40,
                      height: 32,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shimmer Box
// ─────────────────────────────────────────────────────────────────────────────

class _ShimmerBox extends StatelessWidget {
  final Animation<double> animation;
  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  const _ShimmerBox({
    required this.animation,
    this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: borderRadius ?? BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.grey.shade200,
                Colors.grey.shade100,
                Colors.grey.shade200,
              ],
              stops: _calculateStops(),
            ),
          ),
        );
      },
    );
  }

  List<double> _calculateStops() {
    return [
      (animation.value - 0.3).clamp(0.0, 1.0),
      animation.value.clamp(0.0, 1.0),
      (animation.value + 0.3).clamp(0.0, 1.0),
    ];
  }
}
