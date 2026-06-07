import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/text_custom.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Custom Error Widget
// ─────────────────────────────────────────────────────────────────────────────

class CustomErrorWidget extends StatelessWidget {
  final Future<void> Function() onRetry;

  const CustomErrorWidget({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _AnimatedErrorIcon(),
            const SizedBox(height: 32),
            const TextCustom(
              text: 'حدث خطأ ما',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.textPrimary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const TextCustom(
              text: 'تعذر تحميل المنشورات، يرجى المحاولة مرة أخرى',
              fontSize: 15,
              color: ColorsFrave.textSecondary,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            const SizedBox(height: 32),
            _RetryButton(onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated Error Icon
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedErrorIcon extends StatelessWidget {
  const _AnimatedErrorIcon();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.elasticOut,
      builder: (context, scale, _) {
        return Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.red.withOpacity(.12),
                  Colors.red.withOpacity(.05),
                ],
              ),
              border: Border.all(color: Colors.red.withOpacity(.2), width: 2),
            ),
            child: Icon(
              Icons.error_outline_rounded,
              size: 80,
              color: Colors.red.withOpacity(.5),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Retry Button
// ─────────────────────────────────────────────────────────────────────────────

class _RetryButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _RetryButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorsFrave.primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          shadowColor: ColorsFrave.primaryColor.withOpacity(.3),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.refresh_rounded, size: 24),
            SizedBox(width: 12),
            TextCustom(
              text: 'إعادة المحاولة',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
