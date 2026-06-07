// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsFrave.secondaryColor,
        appBar: AppBar(
          backgroundColor: ColorsFrave.secondaryColor,
          elevation: 0,
          centerTitle: true,
          title: TextCustom(
            text: 'الشروط والأحكام',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: ColorsFrave.primaryColor,
          ),
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Container(
              decoration: BoxDecoration(
                color: ColorsFrave.primaryColor.withOpacity(.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                color: ColorsFrave.primaryColor,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Section
                _buildHeaderSection(),
                const SizedBox(height: 20),

                // Introduction
                _buildIntroductionCard(),
                const SizedBox(height: 16),

                // Services Provided
                _buildSectionCard(
                  icon: Icons.apps_rounded,
                  title: 'الخدمات المقدمة',
                  content:
                      'يُقدّم تطبيق نقش الابتكار خدمات مجتمعية وإعلامية رقمية تشمل: عرض الفعاليات والأنشطة المحلية، فرص التطوع، المقالات، والإعلانات.',
                ),
                const SizedBox(height: 16),

                // Registration and Accounts
                _buildSectionCard(
                  icon: Icons.person_add_rounded,
                  title: 'التسجيل والحسابات',
                  content:
                      'يلتزم المستخدم عند التسجيل بتقديم معلومات صحيحة وكاملة ومحدثة، ويُحظر استخدام بيانات مضللة أو انتحال هوية أشخاص أو جهات أخرى. للمؤسسة الحق في تعليق أو حذف أي حساب في حال مخالفة الشروط أو الأنظمة المرعية في المملكة العربية السعودية.',
                ),
                const SizedBox(height: 16),

                // Content and Posts
                _buildSectionCard(
                  icon: Icons.article_rounded,
                  title: 'المحتوى والمشاركات',
                  content:
                      'يتحمل المستخدم المسؤولية الكاملة عن أي محتوى يقوم بنشره أو مشاركته داخل التطبيق، ويُمنع نشر أي محتوى مخالف للشريعة الإسلامية أو الأنظمة السعودية أو الآداب العامة. تحتفظ المؤسسة بحق حذف أو تعديل أي محتوى ترى أنه مخالف دون إشعار مسبق.',
                ),
                const SizedBox(height: 16),

                // Advertisements
                _buildSectionCard(
                  icon: Icons.campaign_rounded,
                  title: 'الإعلانات والراعيات',
                  content:
                      'تُعرض الإعلانات داخل التطبيق وفق تراخيص رسمية صادرة من وزارة الإعلام، ولا تتحمل المؤسسة أي مسؤولية عن محتوى الإعلانات أو المنتجات المعروضة من قبل أطراف ثالثة. كما يُمنع على المستخدمين نشر إعلانات شخصية أو تجارية دون موافقة المؤسسة.',
                ),
                const SizedBox(height: 16),

                // Intellectual Property
                _buildSectionCard(
                  icon: Icons.copyright_rounded,
                  title: 'الملكية الفكرية',
                  content:
                      'جميع حقوق الملكية الفكرية، بما في ذلك التصاميم والشعارات والمحتوى النصي والمرئي والبرمجي، تعود ملكيتها الكاملة لمؤسسة نقش الابتكار، ويحظر نسخ أو إعادة توزيع أي جزء منها دون إذن كتابي مسبق من المؤسسة.',
                ),
                const SizedBox(height: 16),

                // Disclaimer
                _buildSectionCard(
                  icon: Icons.warning_rounded,
                  title: 'إخلاء المسؤولية',
                  content:
                      'لا تتحمل المؤسسة أي مسؤولية عن الأضرار المباشرة أو غير المباشرة الناتجة عن استخدام التطبيق أو أي من محتوياته، كما لا تضمن المؤسسة استمرارية الخدمة دون انقطاع، أو خلوها من الأخطاء التقنية.',
                ),
                const SizedBox(height: 16),

                // Terms Updates
                _buildSectionCard(
                  icon: Icons.update_rounded,
                  title: 'التعديلات على الشروط',
                  content:
                      'تحتفظ مؤسسة نقش الابتكار بحق تعديل أو تحديث هذه الشروط في أي وقت، ويُعد استمرار المستخدم في استخدام التطبيق بعد نشر التعديلات موافقة ضمنية على الشروط المعدّلة.',
                ),
                const SizedBox(height: 16),

                // Applicable Law
                _buildSectionCard(
                  icon: Icons.gavel_rounded,
                  title: 'القانون المعمول به والاختصاص القضائي',
                  content:
                      'تخضع هذه الشروط والأحكام لأنظمة المملكة العربية السعودية ولوائح وزارة التجارة ووزارة الإعلام، ويكون الاختصاص القضائي للمحاكم السعودية في المنطقة الشرقية.',
                ),
                const SizedBox(height: 24),

                // Legal Notice
                _buildLegalNoticeSection(),
                const SizedBox(height: 16),

                // Footer
                _buildFooter(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorsFrave.primaryColor.withOpacity(.15),
            ColorsFrave.primaryColor.withOpacity(.08),
            ColorsFrave.primaryColor.withOpacity(.15),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColorsFrave.primaryColor.withOpacity(.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.description_rounded,
              size: 50,
              color: ColorsFrave.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          TextCustom(
            text: 'الشروط والأحكام',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: ColorsFrave.primaryColor,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextCustom(
              text: 'شروط استخدام التطبيق والخدمات',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ColorsFrave.primaryColor.withOpacity(.9),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroductionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorsFrave.primaryColor.withOpacity(.12),
            ColorsFrave.primaryColor.withOpacity(.06),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ColorsFrave.primaryColor.withOpacity(.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.info_rounded,
                  color: ColorsFrave.primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              TextCustom(
                text: 'المقدمة والتعريفات',
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextCustom(
              text:
                  'تُحدد هذه الشروط والأحكام العلاقة القانونية بين مؤسسة نقش الابتكار والمستخدمين الكرام لتطبيق نقش الابتكار، ويُعد استخدام التطبيق أو أي من خدماته موافقة صريحة على الالتزام بجميع ما ورد في هذه الشروط.',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: ColorsFrave.primaryColor.withOpacity(.95),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorsFrave.primaryColor.withOpacity(.1),
            ColorsFrave.primaryColor.withOpacity(.05),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ColorsFrave.primaryColor.withOpacity(.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: ColorsFrave.primaryColor, size: 24),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextCustom(
                  text: title,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColor,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextCustom(
              text: content,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: ColorsFrave.primaryColor.withOpacity(.95),
              textAlign: TextAlign.justify,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalNoticeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ColorsFrave.primaryColor.withOpacity(.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.verified_rounded,
                  color: ColorsFrave.primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextCustom(
                  text: 'البيانات الرسمية',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildLegalItem(
            icon: Icons.business_rounded,
            text: 'مؤسسة نقش الابتكار – سجل تجاري رقم (7050922405)',
          ),
          const SizedBox(height: 10),
          _buildLegalItem(
            icon: Icons.card_membership_rounded,
            text: 'ترخيص إعلامي رقم (161382) صادر عن وزارة الإعلام',
          ),
        ],
      ),
    );
  }

  Widget _buildLegalItem({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextCustom(
              text: text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ColorsFrave.primaryColor.withOpacity(.9),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 10),
          Icon(icon, color: ColorsFrave.primaryColor.withOpacity(.7), size: 20),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorsFrave.primaryColor.withOpacity(.15),
            ColorsFrave.primaryColor.withOpacity(.08),
          ],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          TextCustom(
            text: 'جميع الحقوق محفوظة © مؤسسة نقش الابتكار 2025',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: ColorsFrave.primaryColor,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          TextCustom(
            text: 'المملكة العربية السعودية',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ColorsFrave.primaryColor.withOpacity(.8),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
