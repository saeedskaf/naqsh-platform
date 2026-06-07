// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:naqsh/presentation/components/text_custom.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class FormFieldFrave extends StatefulWidget {
  static const double defaultBorderRadius = 10.0;
  static const EdgeInsets defaultContentPadding = EdgeInsets.all(15.0);

  final TextEditingController? controller;
  final String? hintText;
  final String? prefix;
  final bool isPassword;
  final TextInputType keyboardType;
  final int maxLine;
  final bool readOnly;
  final double borderRadius;
  final ImageIcon? icon;
  final VoidCallback? onPressed;
  final FormFieldValidator<String>? validator;
  final String? label;
  final Widget? suffixWidget;

  const FormFieldFrave({
    super.key,
    this.controller,
    this.hintText,
    this.prefix,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.maxLine = 1,
    this.readOnly = false,
    this.borderRadius = defaultBorderRadius,
    this.icon,
    this.onPressed,
    this.validator,
    this.label,
    this.suffixWidget,
  });

  @override
  FormFieldFraveState createState() => FormFieldFraveState();
}

class FormFieldFraveState extends State<FormFieldFrave> {
  bool _obscureText = true;

  TextStyle get _inputStyle => GoogleFonts.cairo(
    color: Colors.black87,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  TextStyle get _hintStyle => GoogleFonts.cairo(
    color: Colors.grey.shade400,
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  OutlineInputBorder get _baseBorder => OutlineInputBorder(
    borderRadius: BorderRadius.circular(widget.borderRadius),
    borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
  );

  OutlineInputBorder get _focusedBorder => OutlineInputBorder(
    borderSide: BorderSide(color: ColorsFrave.primaryColor, width: 2),
    borderRadius: BorderRadius.circular(widget.borderRadius),
  );

  OutlineInputBorder get _errorBorder => OutlineInputBorder(
    borderSide: const BorderSide(color: Colors.red, width: 1.5),
    borderRadius: BorderRadius.circular(widget.borderRadius),
  );

  EdgeInsets get _contentPadding => FormFieldFrave.defaultContentPadding;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          TextCustom(
            text: widget.label!,
            color: ColorsFrave.primaryColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: widget.controller,
          style: _inputStyle,
          obscureText: widget.isPassword && _obscureText,
          maxLines: widget.isPassword ? 1 : widget.maxLine,
          readOnly: widget.readOnly,
          keyboardType: widget.keyboardType,
          decoration: _buildInputDecoration(),
          textAlignVertical: _getTextAlignVertical(),
          validator: widget.validator,
          cursorColor: ColorsFrave.primaryColor,
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      border: _baseBorder,
      focusedBorder: _focusedBorder,
      enabledBorder: _baseBorder,
      errorBorder: _errorBorder,
      focusedErrorBorder: _errorBorder,
      disabledBorder: _baseBorder,
      contentPadding: _contentPadding,
      hintText: widget.hintText,
      hintStyle: _hintStyle,
      suffixIcon: _buildSuffixIcon(),
      prefixIcon: _buildPrefixIcon(),
      errorStyle: GoogleFonts.cairo(color: Colors.red, fontSize: 12),
    );
  }

  Widget? _buildSuffixIcon() {
    if (widget.suffixWidget != null) {
      return widget.suffixWidget;
    }

    if (widget.isPassword) {
      return _buildPasswordVisibilityToggle();
    }

    if (widget.icon != null) {
      return _buildCustomIcon();
    }

    return null;
  }

  Widget? _buildPrefixIcon() {
    if (widget.prefix != null) {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text("${widget.prefix} |", style: _inputStyle),
      );
    }

    return null;
  }

  Widget _buildPasswordVisibilityToggle() {
    return GestureDetector(
      onTap: _togglePasswordVisibility,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color: ColorsFrave.primaryColor.withOpacity(0.6),
          size: 20,
        ),
      ),
    );
  }

  Widget _buildCustomIcon() {
    return GestureDetector(
      onTap: widget.onPressed,
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ColorsFrave.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(100),
        ),
        child: widget.icon,
      ),
    );
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  TextAlignVertical _getTextAlignVertical() {
    return widget.isPassword ? TextAlignVertical.center : TextAlignVertical.top;
  }
}
