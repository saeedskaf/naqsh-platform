import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';
import 'package:url_launcher/url_launcher.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Contact Us Screen
// ─────────────────────────────────────────────────────────────────────────────

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsFrave.backgroundColor,
        appBar: _buildAppBar(context),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            _HeaderSection(),
            SizedBox(height: 24),
            _WelcomeCard(),
            SizedBox(height: 24),
            _ContactMethodsSection(),
            SizedBox(height: 24),
            _FooterMessage(),
            SizedBox(height: 20),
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
        text: 'تواصل معنا',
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
// Header Section
// ─────────────────────────────────────────────────────────────────────────────

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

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
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          const TextCustom(
            text: 'نسعد بتواصلك معنا',
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const TextCustom(
              text: 'نحن هنا للإجابة على استفساراتك',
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
// Welcome Card
// ─────────────────────────────────────────────────────────────────────────────

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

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
        children: [
          Icon(
            Icons.chat_bubble_rounded,
            size: 40,
            color: ColorsFrave.primaryColor.withOpacity(.8),
          ),
          const SizedBox(height: 14),
          const TextCustom(
            text:
                'يسرنا تواصلك معنا في أي وقت، فريقنا جاهز لخدمتك والإجابة على جميع استفساراتك',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: ColorsFrave.textSecondary,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contact Methods Section
// ─────────────────────────────────────────────────────────────────────────────

class _ContactMethodsSection extends StatelessWidget {
  const _ContactMethodsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TextCustom(
          text: 'طرق التواصل',
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: ColorsFrave.textPrimary,
        ),
        const SizedBox(height: 16),
        _ContactCard(
          icon: Icons.email_rounded,
          title: 'البريد الإلكتروني',
          subtitle: 'support@naqshalibtikar.com',
          color: ColorsFrave.primaryColor,
          isLtrSubtitle: true,
          onTap: () => _launchUrl('mailto:support@naqshalibtikar.com'),
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.phone_rounded,
          title: 'واتساب',
          subtitle: '+966 56 965 8212',
          color: const Color(0xFF25D366),
          isLtrSubtitle: true,
          onTap: () => _launchUrl('https://wa.me/966569658212'),
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.language_rounded,
          title: 'الموقع الإلكتروني',
          subtitle: 'www.naqshalibtikar.com',
          color: const Color(0xFF5B7C99),
          isLtrSubtitle: true,
          onTap: () => _launchUrl('https://www.naqshalibtikar.com'),
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.play_circle_fill_rounded,
          title: 'يوتيوب',
          subtitle: '@naqshalibtikar',
          color: const Color(0xFFFF0000),
          isLtrSubtitle: true,
          onTap: () => _launchUrl('https://www.youtube.com/@naqshalibtikar'),
        ),
      ],
    );
  }

  static Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contact Card
// ─────────────────────────────────────────────────────────────────────────────

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool isLtrSubtitle;

  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.isLtrSubtitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: ColorsFrave.surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withOpacity(.2)),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withOpacity(.1),
                  borderRadius: BorderRadius.circular(14),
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
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsFrave.textPrimary,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: ColorsFrave.textSecondary,
                      ),
                      textDirection: isLtrSubtitle ? TextDirection.ltr : null,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: color.withOpacity(.5),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Footer Message
// ─────────────────────────────────────────────────────────────────────────────

class _FooterMessage extends StatelessWidget {
  const _FooterMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ColorsFrave.primaryColor.withOpacity(.08),
            ColorsFrave.primaryColor.withOpacity(.04),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ColorsFrave.primaryColor.withOpacity(.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColorsFrave.primaryColor.withOpacity(.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: ColorsFrave.primaryColor,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                  text: 'نحن في خدمتك دائماً',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColor,
                ),
                SizedBox(height: 4),
                TextCustom(
                  text: 'فريق عمل مؤسسة نقش الابتكار',
                  fontSize: 13,
                  color: ColorsFrave.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
