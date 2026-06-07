import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/screens/home/widgets/join_bottom_sheet.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kBenefits = [
  (
    icon: Icons.work_outline_rounded,
    color: Color(0xFF5B7C99),
    title: 'فرص وظيفية',
    description: 'احصل على فرص عمل حصرية في أفضل الشركات',
  ),
  (
    icon: Icons.school_outlined,
    color: Color(0xFFB47EB3),
    title: 'تدريب وتطوير',
    description: 'برامج تدريبية مجانية لتطوير مهاراتك',
  ),
  (
    icon: Icons.celebration_outlined,
    color: Color(0xFFE8956F),
    title: 'فعاليات وأنشطة',
    description: 'شارك في فعاليات مجتمعية وثقافية متنوعة',
  ),
  (
    icon: Icons.group_outlined,
    color: Color(0xFF8FB996),
    title: 'مجتمع نشط',
    description: 'تواصل مع مبدعين ومبتكرين من جميع أنحاء المملكة',
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Join Us Tab
// ─────────────────────────────────────────────────────────────────────────────

class JoinUsTab extends StatelessWidget {
  const JoinUsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          const _Header(),
          const SizedBox(height: 32),
          const TextCustom(
            text: 'لماذا تنضم إلينا؟',
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: ColorsFrave.textPrimary,
          ),
          const SizedBox(height: 20),
          ..._kBenefits.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _BenefitCard(
                icon: b.icon,
                color: b.color,
                title: b.title,
                description: b.description,
              ),
            ),
          ),
          const SizedBox(height: 20),
          _CTAButton(onPressed: () => JoinBottomSheet.show(context)),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Header
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorsFrave.primaryColor, ColorsFrave.primaryLight],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.rocket_launch_rounded,
              color: Colors.white,
              size: 48,
            ),
          ),
          const SizedBox(height: 20),
          const TextCustom(
            text: 'انضم إلى نقش الابتكار',
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const TextCustom(
              text: 'كن جزءاً من مجتمع الإبداع والابتكار',
              fontSize: 14,
              color: Colors.white,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Benefit Card
// ─────────────────────────────────────────────────────────────────────────────

class _BenefitCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const _BenefitCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorsFrave.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                  text: title,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.textPrimary,
                ),
                const SizedBox(height: 4),
                TextCustom(
                  text: description,
                  fontSize: 13,
                  color: ColorsFrave.textSecondary,
                  maxLines: 2,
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
// CTA Button
// ─────────────────────────────────────────────────────────────────────────────

class _CTAButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _CTAButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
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
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.arrow_back_rounded, size: 22),
            SizedBox(width: 12),
            TextCustom(
              text: 'سجل الآن',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
