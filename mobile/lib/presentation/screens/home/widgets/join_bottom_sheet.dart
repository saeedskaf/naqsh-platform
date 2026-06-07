import 'package:flutter/material.dart';
import 'package:naqsh/domain/services/user_services.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/helpers/error_dialog.dart';
import 'package:naqsh/presentation/helpers/success_dialog.dart';
import 'package:naqsh/presentation/helpers/validate_form.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Join Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────

class JoinBottomSheet extends StatefulWidget {
  const JoinBottomSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const JoinBottomSheet(),
    );
  }

  @override
  State<JoinBottomSheet> createState() => _JoinBottomSheetState();
}

class _JoinBottomSheetState extends State<JoinBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _birthdateCtrl = TextEditingController();
  final _nationalityCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _birthdateCtrl.dispose();
    _nationalityCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom + 16;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: screenHeight * 0.75,
        decoration: const BoxDecoration(
          color: ColorsFrave.secondaryColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPadding),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _SheetHeader(),
                const SizedBox(height: 24),
                _buildFormFields(),
                const SizedBox(height: 24),
                _SubmitButton(isLoading: _isLoading, onPressed: _handleSubmit),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    final validators = FormValidators(context);

    return Column(
      children: [
        FormFieldFrave(
          controller: _nameCtrl,
          label: 'الاسم الكامل',
          hintText: 'أدخل اسمك',
          keyboardType: TextInputType.name,
          validator: _requiredValidator('الاسم مطلوب'),
        ),
        const SizedBox(height: 16),
        FormFieldFrave(
          controller: _phoneCtrl,
          label: 'رقم الجوال (واتساب)',
          hintText: '0501234567',
          keyboardType: TextInputType.phone,
          validator: validators.validatedPhoneForm,
        ),
        const SizedBox(height: 16),
        FormFieldFrave(
          controller: _emailCtrl,
          label: 'البريد الإلكتروني',
          hintText: 'example@mail.com',
          keyboardType: TextInputType.emailAddress,
          validator: validators.validatedEmail,
        ),
        const SizedBox(height: 16),
        FormFieldFrave(
          controller: _cityCtrl,
          label: 'المدينة',
          hintText: 'أدخل اسم مدينتك',
          keyboardType: TextInputType.text,
          validator: _requiredValidator('المدينة مطلوبة'),
        ),
        const SizedBox(height: 16),
        _DateField(
          controller: _birthdateCtrl,
          onDateSelected: (date) => setState(() => _birthdateCtrl.text = date),
        ),
        const SizedBox(height: 16),
        FormFieldFrave(
          controller: _nationalityCtrl,
          label: 'الجنسية',
          hintText: 'أدخل جنسيتك',
          keyboardType: TextInputType.text,
          validator: _requiredValidator('الجنسية مطلوبة'),
        ),
        const SizedBox(height: 16),
        FormFieldFrave(
          controller: _bioCtrl,
          label: 'نبذة عني (اختياري)',
          hintText: 'أخبرنا عن نفسك...',
          keyboardType: TextInputType.multiline,
          maxLine: 3,
        ),
      ],
    );
  }

  String? Function(String?) _requiredValidator(String message) {
    return (value) => (value?.isEmpty ?? true) ? message : null;
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_birthdateCtrl.text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      await userServices.joinUs(
        _nameCtrl.text.trim(),
        _phoneCtrl.text.trim(),
        _emailCtrl.text.trim(),
        _cityCtrl.text.trim(),
        _birthdateCtrl.text.trim(),
        _nationalityCtrl.text.trim(),
        _bioCtrl.text.trim().isEmpty ? null : _bioCtrl.text.trim(),
      );

      if (!mounted) return;

      Navigator.pop(context);
      showSuccessDialog(
        context,
        'شكراً لانضمامك إلينا! سوف يتم التواصل معك قريباً',
      );
    } catch (e) {
      if (!mounted) return;
      showErrorDialog(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sheet Header
// ─────────────────────────────────────────────────────────────────────────────

class _SheetHeader extends StatelessWidget {
  const _SheetHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: ColorsFrave.primaryColor.withOpacity(0.3),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        const TextCustom(
          text: 'انضم إلى نقش الابتكار',
          color: ColorsFrave.primaryColor,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        const SizedBox(height: 6),
        TextCustom(
          text: 'ملء البيانات التالية للانضمام إلى مجتمعنا',
          color: ColorsFrave.primaryColor.withOpacity(0.6),
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date Field
// ─────────────────────────────────────────────────────────────────────────────

class _DateField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onDateSelected;

  const _DateField({required this.controller, required this.onDateSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TextCustom(
          text: 'تاريخ الميلاد',
          color: ColorsFrave.primaryColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _selectDate(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  color: ColorsFrave.primaryColor.withOpacity(0.6),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextCustom(
                    text: controller.text.isEmpty
                        ? 'اختر تاريخ ميلادك'
                        : controller.text,
                    color: controller.text.isEmpty
                        ? Colors.grey.shade400
                        : Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ColorsFrave.primaryColor,
              surface: ColorsFrave.secondaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formatted =
          '${picked.year}/${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}';
      onDateSelected(formatted);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Submit Button
// ─────────────────────────────────────────────────────────────────────────────

class _SubmitButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const _SubmitButton({required this.isLoading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(
            ColorsFrave.primaryColor,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        child: isLoading ? _buildLoadingIndicator() : _buildButtonText(),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
      height: 24,
      width: 24,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation(Colors.white.withOpacity(0.9)),
      ),
    );
  }

  Widget _buildButtonText() {
    return const TextCustom(
      text: 'انضم إلينا',
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    );
  }
}
