import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// About Us Screen
// ─────────────────────────────────────────────────────────────────────────────

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsFrave.backgroundColor,
        appBar: _buildAppBar(context),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const _LogoSection(),
            const SizedBox(height: 24),
            const _VisionSection(),
            const SizedBox(height: 16),
            const _MissionSection(),
            const SizedBox(height: 24),
            const _LegalInfoSection(),
            const SizedBox(height: 16),
            const _CopyrightFooter(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: ColorsFrave.primaryColor,
      elevation: 0,
      centerTitle: true,
      title: const TextCustom(
        text: 'من نحن',
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Logo Section
// ─────────────────────────────────────────────────────────────────────────────

class _LogoSection extends StatelessWidget {
  const _LogoSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorsFrave.primaryColor, ColorsFrave.primaryLight],
        ),
        borderRadius: BorderRadius.circular(24),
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
            child: Image.asset('assets/logo_gold.png', height: 70, width: 70),
          ),
          const SizedBox(height: 16),
          const TextCustom(
            text: 'نقش الابتكار',
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const TextCustom(
              text: 'معك نبدأ رحلة الإبداع والتأثير',
              fontSize: 14,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Vision Section
// ─────────────────────────────────────────────────────────────────────────────

class _VisionSection extends StatelessWidget {
  const _VisionSection();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.visibility_rounded,
      title: 'رؤيتنا',
      content:
          'نسعى ان نكون الوجهة الرقمية الرائدة في المملكة لتمكين المؤسسات والافراد من نشر فعالياتهم ومبادراتهم ومحتواهم الإعلامي والتطوعي والثقافي ضمن بيئة متكاملة وموثوقة تعزز المشاركة المجتمعية.',
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mission Section
// ─────────────────────────────────────────────────────────────────────────────

class _MissionSection extends StatelessWidget {
  const _MissionSection();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      icon: Icons.rocket_launch_rounded,
      title: 'رسالتنا',
      child: Column(
        children: [
          _MissionItem(
            icon: Icons.lightbulb_rounded,
            title: 'في نقش... نعيش روح المبادرة',
            description:
                'مبادرة شبابية تصنع أثرا ملموسا في المجتمع معرفيًا وثقافيًا، من خلال تحفيز المواهب والمبادرات للمشاركة والتأثير، مما يثري الوعي والإبداع.',
          ),
          const SizedBox(height: 12),
          _MissionItem(
            icon: Icons.campaign_rounded,
            title: 'مع نقش... كن صوت المجتمع',
            isHighlight: true,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Card
// ─────────────────────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? content;
  final Widget? child;

  const _SectionCard({
    required this.icon,
    required this.title,
    this.content,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorsFrave.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorsFrave.primaryColor.withOpacity(.15)),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ColorsFrave.primaryColor.withOpacity(.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: ColorsFrave.primaryColor, size: 24),
              ),
              const SizedBox(width: 12),
              TextCustom(
                text: title,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (content != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ColorsFrave.primaryColor.withOpacity(.05),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextCustom(
                text: content!,
                fontSize: 15,
                color: ColorsFrave.textPrimary,
                textAlign: TextAlign.justify,
              ),
            ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mission Item
// ─────────────────────────────────────────────────────────────────────────────

class _MissionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final bool isHighlight;

  const _MissionItem({
    required this.icon,
    required this.title,
    this.description,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlight
            ? ColorsFrave.primaryColor.withOpacity(.1)
            : ColorsFrave.primaryColor.withOpacity(.05),
        borderRadius: BorderRadius.circular(14),
        border: isHighlight
            ? Border.all(
                color: ColorsFrave.primaryColor.withOpacity(.3),
                width: 2,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ColorsFrave.primaryColor.withOpacity(.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: ColorsFrave.primaryColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextCustom(
                  text: title,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColor,
                ),
              ),
            ],
          ),
          if (description != null) ...[
            const SizedBox(height: 12),
            TextCustom(
              text: description!,
              fontSize: 14,
              color: ColorsFrave.textSecondary,
              textAlign: TextAlign.justify,
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Legal Info Section
// ─────────────────────────────────────────────────────────────────────────────

class _LegalInfoSection extends StatelessWidget {
  const _LegalInfoSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorsFrave.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorsFrave.primaryColor.withOpacity(.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ColorsFrave.primaryColor.withOpacity(.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.gavel_rounded,
                  color: ColorsFrave.primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const TextCustom(
                text: 'المعلومات القانونية',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const _LegalInfoItem(
            icon: Icons.business_rounded,
            label: 'السجل التجاري',
            value: '7050922405',
          ),
          const SizedBox(height: 12),
          const _LegalInfoItem(
            icon: Icons.card_membership_rounded,
            label: 'الترخيص الإعلامي',
            value: '161382',
          ),
        ],
      ),
    );
  }
}

class _LegalInfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _LegalInfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: ColorsFrave.primaryColor.withOpacity(.7),
                size: 20,
              ),
              const SizedBox(width: 10),
              TextCustom(
                text: label,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: ColorsFrave.textSecondary,
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: ColorsFrave.primaryColor.withOpacity(.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextCustom(
              text: value,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Copyright Footer
// ─────────────────────────────────────────────────────────────────────────────

class _CopyrightFooter extends StatelessWidget {
  const _CopyrightFooter();

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.copyright_rounded,
            color: ColorsFrave.textTertiary,
            size: 16,
          ),
          const SizedBox(width: 8),
          TextCustom(
            text: 'جميع الحقوق محفوظة © نقش الابتكار $currentYear',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ColorsFrave.textSecondary,
          ),
        ],
      ),
    );
  }
}
