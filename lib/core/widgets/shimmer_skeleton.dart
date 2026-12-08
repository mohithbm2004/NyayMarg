import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../theme/app_theme.dart';

class ShimmerSkeleton extends StatelessWidget {
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxShape shape;

  const ShimmerSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.shape = BoxShape.rectangle,
  });

  const ShimmerSkeleton.circle({
    super.key,
    this.width,
    this.height,
  })  : borderRadius = 0,
        shape = BoxShape.circle;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.border.withValues(alpha: 0.5),
      highlightColor: Colors.white,
      period: const Duration(milliseconds: 1500),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: shape,
          borderRadius: shape == BoxShape.circle 
              ? null 
              : BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ShimmerSkeleton.circle(width: 48, height: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerSkeleton(width: MediaQuery.of(context).size.width * 0.4, height: 16),
                    const SizedBox(height: 8),
                    ShimmerSkeleton(width: MediaQuery.of(context).size.width * 0.2, height: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const ShimmerSkeleton(width: double.infinity, height: 14),
          const SizedBox(height: 8),
          const ShimmerSkeleton(width: double.infinity, height: 14),
          const SizedBox(height: 8),
          ShimmerSkeleton(width: MediaQuery.of(context).size.width * 0.6, height: 14),
        ],
      ),
    );
  }
}
