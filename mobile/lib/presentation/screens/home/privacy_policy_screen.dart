// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
            text: 'سياسة الخصوصية',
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

                // Privacy Policy Statement
                _buildPolicyStatementCard(),
                const SizedBox(height: 16),

                // Information Collection
                _buildSectionCard(
                  icon: Icons.assignment_rounded,
                  title: 'جمع المعلومات',
                  content:
                      'نقوم بجمع المعلومات التي تقدم عند التسجيل او التواصل معنا، ولا نقوم بجمع أي بيانات غير ضرورية او دون موافقة المستخدم.',
                ),
                const SizedBox(height: 16),

                // Information Usage
                _buildUsageSection(),
                const SizedBox(height: 16),

                // Information Protection
                _buildSectionCard(
                  icon: Icons.security_rounded,
                  title: 'حماية المعلومات',
                  content:
                      'نستخدم تقنيات وإجراءات أمان لحماية بيانات المستخدمين من الوصول أو التعديل غير المصرح به، ونراجع أنظمة الأمان بشكل دوري للحفاظ على سرية المعلومات.\n\nتلتزم مؤسسة نقش الابتكار بتطبيق أحكام نظام حماية البيانات الشخصية الصادر في المملكة العربية السعودية.',
                ),
                const SizedBox(height: 16),

                // User Rights
                _buildUserRightsSection(),
                const SizedBox(height: 16),

                // Cookies
                _buildSectionCard(
                  icon: Icons.cookie_rounded,
                  title: 'ملفات تعريف الارتباط (Cookies)',
                  content: 'لتحسين الأداء وتخصيص التجربة.',
                ),
                const SizedBox(height: 16),

                // Policy Updates
                _buildSectionCard(
                  icon: Icons.update_rounded,
                  title: 'التحديثات على السياسة',
                  content:
                      'قد يتم تعديل هذه السياسة من وقت لآخر بما يتوافق مع التحديثات التنظيمية أو التقنية، وسيتم اشعار المستخدم عند اجراء أي تغييرات جوهرية.\n\nتخضع هذه السياسة لأنظمة المملكة العربية السعودية، ويعد استخدام التطبيق موافقة ضمنية على احكامها.',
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
              Icons.privacy_tip_rounded,
              size: 50,
              color: ColorsFrave.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          TextCustom(
            text: 'سياسة الخصوصية',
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
              text: 'نحمي خصوصيتك ونحترم بياناتك',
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
                  'تُعد حماية خصوصية المستخدمين أحد أهم أولويات مؤسسة نقش الابتكار، وتلتزم المؤسسة بتطبيق أعلى معايير الأمان والشفافية في جمع البيانات الشخصية واستخدامها، وفقًا لأحكام الأنظمة المعمول بها في المملكة العربية السعودية، بما في ذلك لوائح وزارة التجارة، ووزارة الإعلام.',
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

  Widget _buildPolicyStatementCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: ColorsFrave.primaryColor.withOpacity(.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.15),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextCustom(
        text:
            'نقدر ثقتك في استخدامك لتطبيق نقش، ونلتزم بحماية خصوصياتك وبياناتك الشخصية وفقا للأنظمة المعمول بها في المملكة العربية السعودية.',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: ColorsFrave.primaryColor,
        textAlign: TextAlign.justify,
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

  Widget _buildUsageSection() {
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
                child: Icon(
                  Icons.settings_applications_rounded,
                  color: ColorsFrave.primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              TextCustom(
                text: 'استخدام المعلومات',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.primaryColor,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextCustom(
                  text: 'تستخدم المعلومات فقط للأغراض التالية:',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColor,
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 12),
                _buildUsageItem('تحسين تجربة المستخدم داخل التطبيق.'),
                const SizedBox(height: 8),
                _buildUsageItem(
                  'التواصل بشأن الفعاليات والمبادرات والتحديثات.',
                ),
                const SizedBox(height: 8),
                _buildUsageItem(
                  'إدارة الحسابات، والإعلانات، والمحتوى المجتمعي.',
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ColorsFrave.primaryColor.withOpacity(.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: ColorsFrave.primaryColor.withOpacity(.3),
                      width: 1,
                    ),
                  ),
                  child: TextCustom(
                    text:
                        'لا يتم بيع او مشاركة أي معلومات شخصية مع طرف ثالث الا في نطاق ما يتطلبه النظام او لتشغيل الخدمات بشكل امن.',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ColorsFrave.primaryColor,
                    textAlign: TextAlign.justify,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextCustom(
            text: text,
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: ColorsFrave.primaryColor.withOpacity(.9),
            textAlign: TextAlign.right,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: ColorsFrave.primaryColor.withOpacity(.2),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            size: 14,
            color: ColorsFrave.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildUserRightsSection() {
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
                child: Icon(
                  Icons.person_rounded,
                  color: ColorsFrave.primaryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              TextCustom(
                text: 'حقوق المستخدم',
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColorsFrave.primaryColor,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextCustom(
                  text: 'يحق للمستخدم ما يلي:',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: ColorsFrave.primaryColor,
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 12),
                _buildRightItem(
                  icon: Icons.edit_rounded,
                  text: 'طلب تصحيح او حذف بياناته.',
                ),
                const SizedBox(height: 10),
                _buildRightItem(
                  icon: Icons.support_agent_rounded,
                  text: 'التواصل معنا لطرح أي استفسار بخصوص البيانات الشخصية.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightItem({required IconData icon, required String text}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorsFrave.primaryColor.withOpacity(.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextCustom(
              text: text,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: ColorsFrave.primaryColor.withOpacity(.9),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: ColorsFrave.primaryColor.withOpacity(.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: ColorsFrave.primaryColor),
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
                  Icons.gavel_rounded,
                  color: ColorsFrave.primaryColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextCustom(
                  text: 'الإشعار القانوني والبيانات الرسمية',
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
            text: 'ترخيص إعلامي رقم (161382)',
          ),
          const SizedBox(height: 10),
          _buildLegalItem(
            icon: Icons.location_on_rounded,
            text:
                'تخضع هذه السياسة لأنظمة المملكة العربية السعودية ولوائح وزارة التجارة ووزارة الإعلام.',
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
