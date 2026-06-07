import 'package:flutter/material.dart';
import 'package:naqsh/presentation/components/text_custom.dart';

void errorMessageSnack(BuildContext context, String error) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: TextCustom(text: error, color: Colors.white),
      backgroundColor: Colors.red));
}
