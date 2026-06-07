import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/text_custom.dart';

void showErrorDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.error_outline_rounded,
            color: Colors.red.shade600,
            size: 28,
          ),
        ),
        title: TextCustom(
          text: 'خطأ',
          color: Colors.red.shade600,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          textAlign: TextAlign.center,
        ),
        content: TextCustom(
          text: message,
          color: Colors.black87,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          textAlign: TextAlign.center,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(ctx),
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(Colors.red.shade600),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              child: const TextCustom(
                text: 'حسناً',
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    },
  );
}
