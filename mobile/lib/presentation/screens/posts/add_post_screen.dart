import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:naqsh/domain/services/posts_services.dart';
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/helpers/error_dialog.dart';
import 'package:naqsh/presentation/helpers/success_dialog.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Category Data
// ─────────────────────────────────────────────────────────────────────────────

const _kCategories = [
  // (value: 'jobs', label: 'الوظائف'),
  (value: 'training', label: 'التدريب والتأهيل'),
  // (value: 'ads', label: 'الإعلانات'),
  (value: 'activities', label: 'المقابلات والفعاليات'),
];

// ─────────────────────────────────────────────────────────────────────────────
// Add Post Screen
// ─────────────────────────────────────────────────────────────────────────────

class AddPostScreen extends StatefulWidget {
  const AddPostScreen({super.key});

  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  // Controllers
  final _titleCtrl = TextEditingController();
  final _shortDescCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  // State
  DateTime? _selectedDate;
  String _selectedCategory = 'training';
  final List<File> _selectedImages = [];
  final List<String> _youtubeUrls = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _shortDescCtrl.dispose();
    _contentCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: _buildAppBar(),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildTextFields(),
              const SizedBox(height: 16),
              _DatePickerField(
                selectedDate: _selectedDate,
                onDateSelected: (date) => setState(() => _selectedDate = date),
              ),
              const SizedBox(height: 16),
              _CategoryDropdown(
                selectedCategory: _selectedCategory,
                onChanged: (value) => setState(() => _selectedCategory = value),
              ),
              const SizedBox(height: 24),
              _ImagesSection(
                images: _selectedImages,
                onPickImages: _pickImages,
                onRemoveImage: _removeImage,
              ),
              const SizedBox(height: 24),
              _YoutubeUrlsSection(
                urls: _youtubeUrls,
                onAddUrl: _addYoutubeUrl,
                onRemoveUrl: _removeYoutubeUrl,
              ),
              const SizedBox(height: 32),
              _SubmitButton(isLoading: _isLoading, onPressed: _submitForm),
              const SizedBox(height: 20),
            ],
          ),
        ),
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
        text: 'إضافة منشور جديد',
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildTextFields() {
    return Column(
      children: [
        FormFieldFrave(
          controller: _titleCtrl,
          hintText: 'أدخل عنوان المنشور',
          label: 'العنوان',
          keyboardType: TextInputType.text,
          validator: _requiredValidator('يرجى إدخال العنوان'),
        ),
        const SizedBox(height: 16),
        FormFieldFrave(
          controller: _shortDescCtrl,
          hintText: 'أدخل وصفاً مختصراً',
          label: 'وصف مختصر',
          maxLine: 2,
          keyboardType: TextInputType.text,
          validator: _requiredValidator('يرجى إدخال وصف مختصر'),
        ),
        const SizedBox(height: 16),
        FormFieldFrave(
          controller: _contentCtrl,
          hintText: 'أدخل المحتوى الكامل للمنشور',
          label: 'المحتوى التفصيلي',
          maxLine: 4,
          keyboardType: TextInputType.text,
          validator: _requiredValidator('يرجى إدخال المحتوى'),
        ),
        const SizedBox(height: 16),
        FormFieldFrave(
          controller: _addressCtrl,
          hintText: 'أدخل الموقع',
          label: 'الموقع',
          keyboardType: TextInputType.text,
          validator: _requiredValidator('يرجى إدخال الموقع'),
        ),
      ],
    );
  }

  String? Function(String?) _requiredValidator(String message) {
    return (value) => (value?.isEmpty ?? true) ? message : null;
  }

  Future<void> _pickImages() async {
    final images = await _imagePicker.pickMultiImage(
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 85,
    );

    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((img) => File(img.path)));
      });
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  void _addYoutubeUrl(String url) {
    if (url.isNotEmpty && _isValidYoutubeUrl(url)) {
      setState(() => _youtubeUrls.add(url));
    }
  }

  void _removeYoutubeUrl(int index) {
    setState(() => _youtubeUrls.removeAt(index));
  }

  bool _isValidYoutubeUrl(String url) {
    final youtubeRegex = RegExp(
      r'^(https?://)?(www\.)?(youtube\.com|youtu\.be)/.+$',
      caseSensitive: false,
    );
    return youtubeRegex.hasMatch(url);
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      _showError('يرجى اختيار تاريخ الفعالية');
      return;
    }

    if (_selectedImages.isEmpty) {
      _showError('يرجى اختيار صورة واحدة على الأقل');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await postsServices.addPost(
        title: _titleCtrl.text,
        shortDescription: _shortDescCtrl.text,
        content: _contentCtrl.text,
        address: _addressCtrl.text,
        eventDate: _selectedDate!.toIso8601String().split('T')[0],
        category: _selectedCategory,
        images: _selectedImages,
        youtubeUrls: _youtubeUrls.isNotEmpty ? _youtubeUrls : null,
      );

      _resetForm();

      if (!mounted) return;
      showSuccessDialog(context, 'تم إرسال المنشور إلى إدارة التطبيق بنجاح');
    } catch (e) {
      if (!mounted) return;
      showErrorDialog(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    _titleCtrl.clear();
    _shortDescCtrl.clear();
    _contentCtrl.clear();
    _addressCtrl.clear();
    setState(() {
      _selectedImages.clear();
      _youtubeUrls.clear();
      _selectedDate = null;
      _selectedCategory = 'training';
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date Picker Field
// ─────────────────────────────────────────────────────────────────────────────

class _DatePickerField extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const _DatePickerField({
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TextCustom(
          text: 'تاريخ الفعالية',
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
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: ColorsFrave.primaryColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextCustom(
                    text: selectedDate != null
                        ? selectedDate!.toIso8601String().split('T')[0]
                        : 'اختر تاريخ الفعالية',
                    color: selectedDate != null
                        ? Colors.black87
                        : Colors.grey.shade400,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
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
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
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

    if (picked != null) onDateSelected(picked);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Dropdown
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryDropdown extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onChanged;

  const _CategoryDropdown({
    required this.selectedCategory,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TextCustom(
          text: 'الفئة',
          color: ColorsFrave.primaryColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200, width: 1.5),
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
          ),
          child: DropdownButton<String>(
            value: selectedCategory,
            items: _kCategories
                .map(
                  (cat) => DropdownMenuItem(
                    value: cat.value,
                    child: TextCustom(text: cat.label),
                  ),
                )
                .toList(),
            onChanged: (value) => onChanged(value ?? 'training'),
            isExpanded: true,
            underline: const SizedBox.shrink(),
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Images Section
// ─────────────────────────────────────────────────────────────────────────────

class _ImagesSection extends StatelessWidget {
  final List<File> images;
  final VoidCallback onPickImages;
  final ValueChanged<int> onRemoveImage;

  const _ImagesSection({
    required this.images,
    required this.onPickImages,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TextCustom(
          text: 'الصور',
          color: ColorsFrave.primaryColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        const SizedBox(height: 12),
        _ImagePickerButton(imageCount: images.length, onTap: onPickImages),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 16),
          _ImagesGrid(images: images, onRemove: onRemoveImage),
        ],
      ],
    );
  }
}

class _ImagePickerButton extends StatelessWidget {
  final int imageCount;
  final VoidCallback onTap;

  const _ImagePickerButton({required this.imageCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: ColorsFrave.primaryColor, width: 2),
          borderRadius: BorderRadius.circular(12),
          color: ColorsFrave.primaryColor.withOpacity(0.05),
        ),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.image_search,
                size: 40,
                color: ColorsFrave.primaryColor,
              ),
              const SizedBox(height: 8),
              const TextCustom(
                text: 'اختر الصور',
                color: ColorsFrave.primaryColor,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 4),
              TextCustom(
                text: '$imageCount صورة مختارة',
                fontSize: 12,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagesGrid extends StatelessWidget {
  final List<File> images;
  final ValueChanged<int> onRemove;

  const _ImagesGrid({required this.images, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: images.length,
      itemBuilder: (_, index) =>
          _ImageTile(image: images[index], onRemove: () => onRemove(index)),
    );
  }
}

class _ImageTile extends StatelessWidget {
  final File image;
  final VoidCallback onRemove;

  const _ImageTile({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// YouTube URLs Section
// ─────────────────────────────────────────────────────────────────────────────

class _YoutubeUrlsSection extends StatefulWidget {
  final List<String> urls;
  final ValueChanged<String> onAddUrl;
  final ValueChanged<int> onRemoveUrl;

  const _YoutubeUrlsSection({
    required this.urls,
    required this.onAddUrl,
    required this.onRemoveUrl,
  });

  @override
  State<_YoutubeUrlsSection> createState() => _YoutubeUrlsSectionState();
}

class _YoutubeUrlsSectionState extends State<_YoutubeUrlsSection> {
  final _urlController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _addUrl() {
    final url = _urlController.text.trim();
    if (url.isNotEmpty) {
      widget.onAddUrl(url);
      _urlController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TextCustom(
          text: 'روابط يوتيوب (اختياري)',
          color: ColorsFrave.primaryColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _urlController,
                decoration: InputDecoration(
                  hintText: 'أدخل رابط يوتيوب',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: ColorsFrave.primaryColor,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 15,
                  ),
                  prefixIcon: const Icon(
                    Icons.link,
                    color: ColorsFrave.primaryColor,
                  ),
                ),
                keyboardType: TextInputType.url,
                textDirection: TextDirection.ltr,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: BoxDecoration(
                color: ColorsFrave.primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                onPressed: _addUrl,
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ],
        ),
        if (widget.urls.isNotEmpty) ...[
          const SizedBox(height: 16),
          ...widget.urls.asMap().entries.map(
            (entry) => _YoutubeUrlTile(
              url: entry.value,
              onRemove: () => widget.onRemoveUrl(entry.key),
            ),
          ),
        ],
      ],
    );
  }
}

class _YoutubeUrlTile extends StatelessWidget {
  final String url;
  final VoidCallback onRemove;

  const _YoutubeUrlTile({required this.url, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.play_circle_fill, color: Colors.red.shade600, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              url,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
            ),
          ),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close, color: Colors.red.shade600, size: 20),
          ),
        ],
      ),
    );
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
        child: isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(
                    Colors.white.withOpacity(0.9),
                  ),
                ),
              )
            : const TextCustom(
                text: 'إرسال المنشور',
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
      ),
    );
  }
}
