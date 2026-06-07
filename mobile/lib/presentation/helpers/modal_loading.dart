import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io' show Platform;
import 'package:naqsh/presentation/components/components.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

void modalLoading(BuildContext context) {
  // Lock orientation to portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // For Android: Prevent back button
  if (Platform.isAndroid) {
    SystemChannels.platform.invokeMethod(
      'SystemNavigator.preventPopDuringLoading',
    );
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.white54,
    useRootNavigator: true,
    builder: (context) => Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          content: SizedBox(
            height: 100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextCustom(
                  text: 'نقش الابتكار',
                  color: ColorsFrave.primaryColor,
                  fontWeight: FontWeight.w500,
                ),
                const Divider(),
                const SizedBox(height: 10.0),
                Row(
                  children: [
                    const CircularProgressIndicator(
                      color: ColorsFrave.primaryColor,
                    ),
                    const SizedBox(width: 15.0),
                    TextCustom(text: 'جاري التحميل...'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

// Helper function to reset system settings
void _resetSystemSettings() {
  // Reset orientation
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // For Android: Re-enable back button
  if (Platform.isAndroid) {
    SystemChannels.platform.invokeMethod(
      'SystemNavigator.enablePopDuringLoading',
    );
  }
}

// Mixin for cleanup in stateful widgets
mixin LoadingModalResetMixin<T extends StatefulWidget> on State<T> {
  @override
  void dispose() {
    _resetSystemSettings();
    super.dispose();
  }
}

// Extension method to dismiss the loading modal
extension LoadingModalExtension on BuildContext {
  void dismissLoadingModal() {
    _resetSystemSettings();
    Navigator.of(this, rootNavigator: true).pop();
  }
}
