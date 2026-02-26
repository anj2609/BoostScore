import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class LoadingShimmer extends StatelessWidget {
  const LoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _shimmerBox(180, 40, radius: AppRadius.pill),
                const Spacer(),
                _shimmerCircle(40),
                const SizedBox(width: AppSpacing.sm),
                _shimmerCircle(40),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Main card shimmer
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shimmerBox(200, 20),
                  const SizedBox(height: AppSpacing.sm),
                  _shimmerBox(250, 14),
                  const SizedBox(height: AppSpacing.xxxl),

                  // Gauge area
                  Center(child: _shimmerCircle(180)),
                  const SizedBox(height: AppSpacing.xxl),

                  // Score factors pill
                  Center(child: _shimmerBox(220, 36, radius: AppRadius.pill)),
                  const SizedBox(height: AppSpacing.xl),

                  // Factor cards
                  Row(
                    children: [
                      Expanded(
                        child: _shimmerBox(
                          double.infinity,
                          160,
                          radius: AppRadius.lg,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _shimmerBox(
                          double.infinity,
                          160,
                          radius: AppRadius.lg,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Bottom button
                  _shimmerBox(double.infinity, 48, radius: AppRadius.pill),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _shimmerBox(
    double width,
    double height, {
    double radius = AppRadius.sm,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  static Widget _shimmerCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}
