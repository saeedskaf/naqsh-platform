import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/text_custom.dart';

void showSuccessDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.check_circle_outline_rounded,
            color: Colors.green.shade600,
            size: 28,
          ),
        ),
        title: TextCustom(
          text: 'نجح',
          color: Colors.green.shade600,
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
                backgroundColor: WidgetStatePropertyAll(Colors.green.shade600),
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
