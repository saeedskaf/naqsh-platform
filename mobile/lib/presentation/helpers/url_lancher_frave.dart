// ignore_for_file: avoid_print

import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherFrave {
  Future<void> openMapLaunch(String latitude, String longitude) async {
    var url = 'google.navigation:q=$latitude,$longitude&mode=d';
    var urlGoogleMap =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';

    try {
      bool isLaunched = await launchUrl(Uri.parse(url));
      if (!isLaunched) await launchUrl(Uri.parse(urlGoogleMap));
    } catch (e) {
      print(e);
    }
  }

  Future<void> makePhoneCall(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }

  Future<void> openBrowser(String url) async {
    try {
      if (Platform.isAndroid) {
        AndroidIntent intent = AndroidIntent(
          action: 'action_view',
          data: url,
        );
        await intent.launch();
      } else if (Platform.isIOS) {
        if (!await launchUrl(Uri.parse(url))) {
          throw Exception('Could not launch $url');
        }
      }
    } catch (e) {
      print('Error opening browser: $e');
      throw Exception('Failed to open browser');
    }
  }
}

final urlLauncherFrave = UrlLauncherFrave();
