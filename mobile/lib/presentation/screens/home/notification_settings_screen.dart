import 'package:flutter/material.dart';
import 'package:naqsh/domain/services/notification_settings_service.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// All Categories
// ─────────────────────────────────────────────────────────────────────────────

const _kAllCategories = ['jobs', 'training', 'activities', 'ads'];

// ─────────────────────────────────────────────────────────────────────────────
// Notification Settings Screen
// ─────────────────────────────────────────────────────────────────────────────

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  // Enabled categories from API
  List<String> _enabledCategories = [];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // ───────────────────────────────────────────────────────────────────────────
  // API Calls
  // ───────────────────────────────────────────────────────────────────────────

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await notificationSettingsServices.getSettings();

      // Parse enabled_categories from response
      final categories = response['enabled_categories'];
      if (categories is List) {
        _enabledCategories = categories.map((e) => e.toString()).toList();
      } else {
        // Default to all enabled if not found
        _enabledCategories = List.from(_kAllCategories);
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);

    try {
      // Try PUT first, if fails try PATCH
      await notificationSettingsServices.updateSettings(_enabledCategories);
      _showSuccess('تم حفظ الإعدادات بنجاح');
    } catch (e) {
      try {
        await notificationSettingsServices.patchSettings(_enabledCategories);
        _showSuccess('تم حفظ الإعدادات بنجاح');
      } catch (e2) {
        _showError(e2.toString());
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Toggle Handlers
  // ───────────────────────────────────────────────────────────────────────────

  bool get _allEnabled =>
      _kAllCategories.every((c) => _enabledCategories.contains(c));

  bool _isCategoryEnabled(String category) =>
      _enabledCategories.contains(category);

  void _toggleAll(bool value) {
    setState(() {
      if (value) {
        _enabledCategories = List.from(_kAllCategories);
      } else {
        _enabledCategories = [];
      }
    });
    _saveSettings();
  }

  void _toggleCategory(String category, bool value) {
    setState(() {
      if (value) {
        if (!_enabledCategories.contains(category)) {
          _enabledCategories.add(category);
        }
      } else {
        _enabledCategories.remove(category);
      }
    });
    _saveSettings();
  }

  // ───────────────────────────────────────────────────────────────────────────
  // UI Helpers
  // ───────────────────────────────────────────────────────────────────────────

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Build
  // ───────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ColorsFrave.backgroundColor,
        appBar: _buildAppBar(),
        body: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: ColorsFrave.primaryColor,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      title: const TextCustom(
        text: 'إعدادات الإشعارات',
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      actions: [
        if (_isSaving)
          const Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: ColorsFrave.primaryColor),
      );
    }

    if (_error != null) {
      return _ErrorView(error: _error!, onRetry: _loadSettings);
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _HeaderSection(),
        const SizedBox(height: 24),
        _MainToggleCard(isEnabled: _allEnabled, onChanged: _toggleAll),
        const SizedBox(height: 24),
        const _SectionTitle(title: 'إشعارات الفئات'),
        const SizedBox(height: 12),
        _CategoryToggle(
          icon: Icons.work_outline_rounded,
          title: 'الوظائف',
          subtitle: 'إشعارات فرص العمل الجديدة',
          color: const Color(0xFF5B7C99),
          isEnabled: _isCategoryEnabled('jobs'),
          onChanged: (value) => _toggleCategory('jobs', value),
        ),
        _CategoryToggle(
          icon: Icons.school_outlined,
          title: 'التدريب والتأهيل',
          subtitle: 'إشعارات البرامج التدريبية',
          color: const Color(0xFFB47EB3),
          isEnabled: _isCategoryEnabled('training'),
          onChanged: (value) => _toggleCategory('training', value),
        ),
        _CategoryToggle(
          icon: Icons.celebration_outlined,
          title: 'المقابلات والفعاليات',
          subtitle: 'إشعارات الفعاليات والأنشطة',
          color: const Color(0xFFE8956F),
          isEnabled: _isCategoryEnabled('activities'),
          onChanged: (value) => _toggleCategory('activities', value),
        ),
        _CategoryToggle(
          icon: Icons.campaign_outlined,
          title: 'الإعلانات',
          subtitle: 'إشعارات الإعلانات العامة',
          color: const Color(0xFFD4879C),
          isEnabled: _isCategoryEnabled('ads'),
          onChanged: (value) => _toggleCategory('ads', value),
        ),
        const SizedBox(height: 32),
        const _InfoNote(),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Error View
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.withOpacity(.5),
            ),
            const SizedBox(height: 16),
            const TextCustom(
              text: 'حدث خطأ',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.textPrimary,
            ),
            const SizedBox(height: 8),
            TextCustom(
              text: error,
              fontSize: 14,
              color: ColorsFrave.textSecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: FilledButton.styleFrom(
                backgroundColor: ColorsFrave.primaryColor,
              ),
            ),
          ],
        ),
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
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ColorsFrave.primaryColor.withOpacity(.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.notifications_outlined,
            color: ColorsFrave.primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextCustom(
              text: 'إعدادات الإشعارات',
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: ColorsFrave.textPrimary,
            ),
            SizedBox(height: 2),
            TextCustom(
              text: 'تحكم في الإشعارات التي تريد استلامها',
              fontSize: 13,
              color: ColorsFrave.textSecondary,
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Toggle Card
// ─────────────────────────────────────────────────────────────────────────────

class _MainToggleCard extends StatelessWidget {
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  const _MainToggleCard({required this.isEnabled, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isEnabled
              ? [ColorsFrave.primaryColor, ColorsFrave.primaryLight]
              : [Colors.grey.shade400, Colors.grey.shade500],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (isEnabled ? ColorsFrave.primaryColor : Colors.grey)
                .withOpacity(.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isEnabled ? Icons.notifications_active : Icons.notifications_off,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TextCustom(
                  text: 'جميع الإشعارات',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                const SizedBox(height: 4),
                TextCustom(
                  text: isEnabled ? 'الإشعارات مفعلة' : 'الإشعارات متوقفة',
                  fontSize: 13,
                  color: Colors.white.withOpacity(.85),
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: Colors.white.withOpacity(.4),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.white.withOpacity(.3),
          ),
        ],
      ),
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
    return TextCustom(
      text: title,
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: ColorsFrave.textPrimary,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Toggle
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  const _CategoryToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.isEnabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorsFrave.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isEnabled
              ? color.withOpacity(.3)
              : Colors.grey.withOpacity(.15),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                  text: title,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: ColorsFrave.textPrimary,
                ),
                const SizedBox(height: 2),
                TextCustom(
                  text: subtitle,
                  fontSize: 12,
                  color: ColorsFrave.textTertiary,
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: onChanged,
            activeColor: color,
            activeTrackColor: color.withOpacity(.3),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info Note
// ─────────────────────────────────────────────────────────────────────────────

class _InfoNote extends StatelessWidget {
  const _InfoNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue.shade600, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: TextCustom(
              text:
                  'تأكد من تفعيل الإشعارات في إعدادات جهازك للحصول على التنبيهات',
              fontSize: 13,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
