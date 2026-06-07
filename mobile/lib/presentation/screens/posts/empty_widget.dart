import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/text_custom.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Empty Widget
// ─────────────────────────────────────────────────────────────────────────────

class EmptyWidget extends StatelessWidget {
  const EmptyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _AnimatedIcon(
              icon: Icons.inbox_outlined,
              color: ColorsFrave.primaryColor,
            ),
            const SizedBox(height: 32),
            const TextCustom(
              text: 'لا توجد منشورات',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.textPrimary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const TextCustom(
              text:
                  'لا توجد منشورات متاحة في الوقت الحالي\nتحقق مرة أخرى لاحقاً',
              fontSize: 15,
              color: ColorsFrave.textSecondary,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
            const SizedBox(height: 32),
            const _ComingSoonBadge(),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated Icon
// ─────────────────────────────────────────────────────────────────────────────

class _AnimatedIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _AnimatedIcon({required this.icon, required this.color});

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
                colors: [color.withOpacity(.12), color.withOpacity(.05)],
              ),
              border: Border.all(color: color.withOpacity(.2), width: 2),
            ),
            child: Icon(icon, size: 80, color: color.withOpacity(.4)),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Coming Soon Badge
// ─────────────────────────────────────────────────────────────────────────────

class _ComingSoonBadge extends StatelessWidget {
  const _ComingSoonBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorsFrave.primaryColor.withOpacity(.15)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome_outlined,
            color: ColorsFrave.primaryColor,
            size: 20,
          ),
          SizedBox(width: 8),
          TextCustom(
            text: 'ترقب محتوى جديد قريباً',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ColorsFrave.primaryColor,
          ),
        ],
      ),
    );
  }
}
