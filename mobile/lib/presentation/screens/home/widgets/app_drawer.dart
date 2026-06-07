import 'package:flutter/material.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Menu Items Data
// ─────────────────────────────────────────────────────────────────────────────

const _kContentMenuItems = [
  (
    icon: Icons.add_circle_outline_rounded,
    label: 'إضافة منشور',
    route: 'add_post',
    color: ColorsFrave.primaryColor,
  ),
  (
    icon: Icons.notifications_outlined,
    label: 'إعدادات الإشعارات',
    route: 'notification_settings',
    color: Color(0xFFE8956F),
  ),
];

const _kAboutMenuItems = [
  (
    icon: Icons.info_outline_rounded,
    label: 'من نحن',
    route: 'about',
    color: Color(0xFF6B9FAE),
  ),
  (
    icon: Icons.mail_outline_rounded,
    label: 'تواصل معنا',
    route: 'contact',
    color: Color(0xFF8FB996),
  ),
];

const _kPolicyMenuItems = [
  (
    icon: Icons.privacy_tip_outlined,
    label: 'سياسة الخصوصية',
    route: 'privacy',
    color: Color(0xFFE8956F),
  ),
  (
    icon: Icons.article_outlined,
    label: 'الشروط والأحكام',
    route: 'terms',
    color: Color(0xFFB47EB3),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// App Drawer
// ─────────────────────────────────────────────────────────────────────────────

class AppDrawer extends StatelessWidget {
  final void Function(String route) onTapItem;

  const AppDrawer({super.key, required this.onTapItem});

  @override
  Widget build(BuildContext context) {
    final drawerWidth = MediaQuery.of(context).size.width * 0.78;

    return Drawer(
      width: drawerWidth,
      backgroundColor: ColorsFrave.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          bottomLeft: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const _DrawerHeader(),
            const SizedBox(height: 16),
            Expanded(child: _DrawerMenu(onTapItem: onTapItem)),
            const _DrawerFooter(),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drawer Header
// ─────────────────────────────────────────────────────────────────────────────

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ColorsFrave.primaryColor, ColorsFrave.primaryLight],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: ColorsFrave.primaryColor.withOpacity(.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildLogo(),
          const SizedBox(width: 16),
          Expanded(child: _buildUserInfo()),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(.3), width: 2),
      ),
      child: Image.asset('assets/logo_gold.png', width: 36, height: 36),
    );
  }

  Widget _buildUserInfo() {
    return FutureBuilder<String?>(
      future: secureStorage.readName(),
      builder: (context, snapshot) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextCustom(
              text: snapshot.data ?? 'مرحباً بك',
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
            const SizedBox(height: 4),
            TextCustom(
              text: 'نقش الابتكار',
              color: Colors.white.withOpacity(.85),
              fontSize: 13,
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drawer Menu
// ─────────────────────────────────────────────────────────────────────────────

class _DrawerMenu extends StatelessWidget {
  final void Function(String route) onTapItem;

  const _DrawerMenu({required this.onTapItem});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: secureStorage.readName(),
      builder: (context, snapshot) {
        final isLoggedIn = snapshot.hasData && snapshot.data != null;

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            if (isLoggedIn) ...[
              const _SectionTitle(title: 'إدارة المحتوى'),
              ..._kContentMenuItems.map(
                (item) => _DrawerItem(
                  icon: item.icon,
                  label: item.label,
                  color: item.color,
                  onTap: () => onTapItem(item.route),
                ),
              ),
              const SizedBox(height: 8),
            ],
            const _SectionTitle(title: 'عن التطبيق'),
            ..._kAboutMenuItems.map(
              (item) => _DrawerItem(
                icon: item.icon,
                label: item.label,
                color: item.color,
                onTap: () => onTapItem(item.route),
              ),
            ),
            const SizedBox(height: 12),
            const _SectionTitle(title: 'الأنظمة والسياسات'),
            ..._kPolicyMenuItems.map(
              (item) => _DrawerItem(
                icon: item.icon,
                label: item.label,
                color: item.color,
                onTap: () => onTapItem(item.route),
              ),
            ),
            const SizedBox(height: 16),
            _buildAuthItem(isLoggedIn),
          ],
        );
      },
    );
  }

  Widget _buildAuthItem(bool isLoggedIn) {
    if (isLoggedIn) {
      return _DrawerItem(
        icon: Icons.logout_rounded,
        label: 'تسجيل الخروج',
        color: ColorsFrave.accentCoral,
        isDestructive: true,
        onTap: () => onTapItem('logout'),
      );
    }

    return _DrawerItem(
      icon: Icons.login_rounded,
      label: 'تسجيل الدخول',
      color: ColorsFrave.primaryColor,
      onTap: () => onTapItem('login'),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Title
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      child: TextCustom(
        text: title,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: ColorsFrave.textSecondary,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drawer Item
// ─────────────────────────────────────────────────────────────────────────────

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isDestructive;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: color.withOpacity(.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(.1)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: TextCustom(
                    text: label,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDestructive ? color : ColorsFrave.textPrimary,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: color.withOpacity(.4),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Drawer Footer
// ─────────────────────────────────────────────────────────────────────────────

class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorsFrave.secondaryColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorsFrave.primaryColor.withOpacity(.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.copyright_rounded,
            size: 16,
            color: ColorsFrave.textSecondary,
          ),
          const SizedBox(width: 8),
          TextCustom(
            text: '$currentYear © نقش الابتكار',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: ColorsFrave.textSecondary,
          ),
        ],
      ),
    );
  }
}
