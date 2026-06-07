// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;
import 'package:naqsh/data/env/environment.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/models/response/user_response.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class UserServices {
  // ─────────────────────────────────────────────────────────────────────────
  // FCM Device Registration
  // ─────────────────────────────────────────────────────────────────────────

  /// Register device FCM token to backend
  /// Called on first app open (regardless of login status)
  Future<void> registerDeviceToApi() async {
    try {
      // Check if device is already registered
      final isRegistered = await secureStorage.isDeviceRegistered();
      if (isRegistered) {
        print("FCM: Device already registered");
        return;
      }

      // Request permission for notifications
      NotificationSettings settings = await FirebaseMessaging.instance
          .requestPermission(alert: true, badge: true, sound: true);

      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        print("FCM: User declined permissions");
        return;
      }

      // Get the FCM token
      final fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken == null) {
        print("FCM: Unable to get FCM token");
        return;
      }

      print("FCM Token: $fcmToken");

      // Determine device type based on platform
      String deviceType;
      try {
        deviceType = Platform.isAndroid ? "android" : "ios";
      } catch (e) {
        deviceType = "unknown";
      }

      // Use FCM token as device ID
      final deviceId = fcmToken;

      // Get auth token (optional - may be null if not logged in)
      final authToken = await secureStorage.readToken();

      // Build headers
      final headers = <String, String>{"Content-Type": "application/json"};

      // Add auth header if user is logged in
      if (authToken != null && authToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $authToken';
      }

      // Send data to API
      var uri = Uri.parse(Environment.registerDeviceEndpoint);
      final res = await http.post(
        uri,
        headers: headers,
        body: jsonEncode({
          "registration_token": fcmToken,
          "device_type": deviceType,
          "device_id": deviceId,
        }),
      );

      // Log the response
      print("FCM device register status: ${res.statusCode}");
      print("FCM device register response: ${res.body}");

      if (res.statusCode == 200 || res.statusCode == 201) {
        print("FCM: Device registered successfully");
        // Mark device as registered
        await secureStorage.setDeviceRegistered(true);
      } else {
        print("FCM: Device registration failed (status: ${res.statusCode})");
      }
    } catch (e) {
      print("FCM: Error registering device: $e");
    }
  }

  /// Get FCM token for device registration
  Future<String?> _getFcmToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      print("FCM: Error getting token: $e");
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Authentication
  // ─────────────────────────────────────────────────────────────────────────

  Future<User> login(String email, String password) async {
    // Get FCM token to send with login
    final fcmToken = await _getFcmToken();
    print("FCM Token for login: $fcmToken");

    var uri = Uri.parse(Environment.loginEndpoint);
    var response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, dynamic>{
        "email": email,
        "password": password,
        if (fcmToken != null) "fcm_device": fcmToken,
      }),
    );
    var responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      User user = User.fromJson(responseBody['user']);
      await secureStorage.persistenToken(responseBody['access']);
      await secureStorage.persistenName(user.name!);

      return user;
    } else {
      if (responseBody['non_field_errors'] != null &&
          responseBody['non_field_errors'][0] == "Invalid email or password.") {
        throw ("البريد الإلكتروني أو كلمة المرور غير صحيحة");
      }
      throw Exception('Login failed');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Registration
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> register(String email, String name, String password) async {
    var uri = Uri.parse(Environment.registerEndpoint);
    var response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        "email": email,
        "name": name,
        "password": password,
      }),
    );
    var responseBody = jsonDecode(response.body);

    if (response.statusCode == 201) {
      print("Register success: $responseBody");
    } else {
      // Handle common errors
      if (responseBody['email'] != null) {
        throw ("البريد الإلكتروني مستخدم بالفعل");
      }
      if (responseBody['password'] != null) {
        throw ("كلمة المرور ضعيفة جداً");
      }
      if (responseBody['detail'] != null) {
        throw (responseBody['detail'].toString());
      }
      throw Exception('Registration failed');
    }
  }

  Future<void> verifyEmail(String email, String code) async {
    var uri = Uri.parse(Environment.verifyEmailEndpoint);
    var response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{"email": email, "code": code}),
    );
    var responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      print("Email verified: $responseBody");
    } else {
      if (responseBody['code'] != null) {
        throw ("رمز التحقق غير صالح");
      }
      if (responseBody['detail'] != null) {
        throw (responseBody['detail'].toString());
      }
      throw Exception('Email verification failed');
    }
  }

  Future<void> resendVerification(String email) async {
    var uri = Uri.parse(Environment.resendVerificationEndpoint);
    var response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{"email": email}),
    );
    var responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      print("Verification code resent: $responseBody");
    } else {
      if (responseBody['detail'] != null) {
        throw (responseBody['detail'].toString());
      }
      throw Exception('Resend verification failed');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Password Reset
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> sendResetCode(String email) async {
    var url = Uri.parse(Environment.sendResetCodeEndpoint);
    var response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{"email": email}),
    );
    var responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      print(responseBody);
    } else {
      if (responseBody['non_field_errors'] != null &&
          responseBody['non_field_errors'][0] ==
              "No account found with this email.") {
        throw ("لا يوجد حساب مرتبط بهذا البريد الإلكتروني");
      }
      throw Exception('Verification failed');
    }
  }

  Future<void> verifyResetCode(String code, String newPassword) async {
    var url = Uri.parse(Environment.verifyResetCodeEndpoint);
    var response = await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        "code": code,
        "new_password": newPassword,
      }),
    );
    var responseBody = jsonDecode(response.body);

    if (response.statusCode == 200) {
      print(responseBody);
    } else {
      if (responseBody['code'] != null &&
          responseBody['code'][0] ==
              "Invalid or already used verification code.") {
        throw ("رمز التحقق غير صالح أو تم استخدامه بالفعل");
      }
      throw Exception('Reset password failed');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Join Us
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> joinUs(
    String fullName,
    String phone,
    String email,
    String city,
    String birthdate,
    String nationality,
    String? bio,
  ) async {
    var uri = Uri.parse(Environment.joinUsEndpoint);
    var response = await http.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        "full_name": fullName,
        "phone": phone,
        "email": email,
        "city": city,
        "birthdate": birthdate,
        "nationality": nationality,
        if (bio != null) "about_me": bio,
      }),
    );
    var responseBody = jsonDecode(response.body);

    if (response.statusCode == 201) {
      print(responseBody);
    } else {
      throw Exception('Join us failed');
    }
  }
}

final userServices = UserServices();
