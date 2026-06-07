import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/text_custom.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

class BtnFrave extends StatelessWidget {
  final String text;
  final Color color;
  final Color? borderColor;
  final double borderWidth;
  final double height;
  final double width;
  final double borderRadius;
  final Color textColor;
  final FontWeight fontWeight;
  final double fontSize;
  final VoidCallback? onPressed;

  const BtnFrave({
    super.key,
    required this.text,
    this.color = ColorsFrave.primaryColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.height = 45,
    this.width = double.infinity,
    this.borderRadius = 10.0,
    this.textColor = Colors.white,
    this.fontWeight = FontWeight.normal,
    this.fontSize = 16,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: width,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: borderColor != null
                ? BorderSide(color: borderColor!, width: borderWidth)
                : BorderSide.none,
          ),
        ),
        onPressed: onPressed,
        child: Center(
          child: TextCustom(
            text: text,
            fontSize: fontSize,
            color: textColor,
            fontWeight: fontWeight,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
