import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io' show Platform;

import 'package:naqsh/domain/bloc/advertisements/advertisements_bloc.dart';
import 'package:naqsh/domain/bloc/notifications/notifications_bloc.dart';
import 'package:naqsh/domain/bloc/polls/polls_bloc.dart';
import 'package:naqsh/domain/bloc/posts/posts_bloc.dart';
import 'package:naqsh/domain/bloc/user/user_bloc.dart';
import 'package:naqsh/data/local_secure/secure_storage.dart';
import 'package:naqsh/domain/services/deep_link_service.dart';
import 'package:naqsh/domain/services/deep_link_navigator.dart';
import 'package:naqsh/domain/services/user_services.dart';
import 'package:naqsh/presentation/screens/intro/checking_login_screen.dart';
import 'package:naqsh/presentation/themes/colors_frave.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────

const _kChannelId = 'naqsh_channel';
const _kChannelName = 'Naqsh Notifications';
const _kChannelDescription = 'Notifications for Naqsh app';
const _kNavigationDelay = Duration(milliseconds: 500);
const _kApnsRetryDelay = Duration(seconds: 3);

final _notificationsPlugin = FlutterLocalNotificationsPlugin();

const _channel = AndroidNotificationChannel(
  _kChannelId,
  _kChannelName,
  description: _kChannelDescription,
  importance: Importance.high,
);

// ─────────────────────────────────────────────────────────────────────────────
// Background Handler
// ─────────────────────────────────────────────────────────────────────────────

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Background notification: ${message.notification?.title}');
}

// ─────────────────────────────────────────────────────────────────────────────
// Notification Service
// ─────────────────────────────────────────────────────────────────────────────

class NotificationService {
  NotificationService._();

  static Future<void> initialize() async {
    await _initLocalNotifications();
    await _requestPermissions();
    await _setupFirebaseMessaging();
    _logFcmToken();

    // Register device to backend (first app open only)
    _registerDevice();
  }

  /// Register FCM device token to backend on first app open only
  static Future<void> _registerDevice() async {
    try {
      // Check if device is already registered (skip if already done)
      final isRegistered = await secureStorage.isDeviceRegistered();
      if (isRegistered) {
        debugPrint('📱 Device already registered, skipping');
        return;
      }

      // Register device to backend
      await userServices.registerDeviceToApi();

      // Mark device as registered so we don't register again
      await secureStorage.setDeviceRegistered(true);
      debugPrint('✅ Device registered successfully');
    } catch (e) {
      debugPrint('⚠️ Failed to register device: $e');
    }
  }

  static Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _notificationsPlugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    if (Platform.isAndroid) {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);
    }
  }

  static Future<void> _requestPermissions() async {
    final messaging = FirebaseMessaging.instance;

    if (Platform.isIOS) {
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      final settings = await messaging.requestPermission();
      final isAuthorized =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      if (isAuthorized) await _getApnsToken();
    } else {
      await messaging.requestPermission();
    }
  }

  static Future<void> _getApnsToken() async {
    var token = await FirebaseMessaging.instance.getAPNSToken();
    if (token == null) {
      await Future.delayed(_kApnsRetryDelay);
      token = await FirebaseMessaging.instance.getAPNSToken();
    }
    if (token != null) debugPrint('APNS Token: $token');
  }

  static Future<void> _setupFirebaseMessaging() async {
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationNavigation);
    FirebaseMessaging.instance.onTokenRefresh.listen(_onTokenRefresh);

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) _handleNotificationNavigation(initialMessage);
  }

  static void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('📥 Foreground notification received');
    debugPrint('📥 FCM Data: ${message.data}');

    final notification = message.notification;
    if (notification == null || !Platform.isAndroid) return;

    _notificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: _encodePayload(message.data),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Notification Navigation
  // ─────────────────────────────────────────────────────────────────────────

  static void _handleNotificationNavigation(RemoteMessage message) {
    debugPrint('📬 FCM notification opened');
    debugPrint('📬 Data: ${message.data}');

    final (postId, postSlug) = _extractPostInfo(message.data);
    debugPrint('📬 Extracted: postId=$postId, postSlug=$postSlug');

    if (postId != null || postSlug != null) {
      Future.delayed(_kNavigationDelay, () {
        DeepLinkNavigator.navigateToPost(postId: postId, postSlug: postSlug);
      });
    } else {
      debugPrint('⚠️ No postId or postSlug found in FCM data');
    }
  }

  static void _onNotificationTapped(NotificationResponse response) {
    debugPrint('📲 Notification tapped from notification center');
    debugPrint('📲 Payload: ${response.payload}');

    if (response.payload == null || response.payload!.isEmpty) {
      debugPrint('⚠️ No payload in notification');
      return;
    }

    final data = _decodePayload(response.payload!);
    debugPrint('📲 Decoded data: $data');

    final (postId, postSlug) = _extractPostInfo(data);
    debugPrint('📲 Extracted: postId=$postId, postSlug=$postSlug');

    if (postId != null || postSlug != null) {
      DeepLinkNavigator.navigateToPost(postId: postId, postSlug: postSlug);
    } else {
      debugPrint('⚠️ No postId or postSlug found');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Payload Helpers
  // ─────────────────────────────────────────────────────────────────────────

  /// Extract post ID and slug from notification payload
  static (int?, String?) _extractPostInfo(Map<String, dynamic> data) {
    // Extract post ID
    final id = data['post_id'] ?? data['postId'] ?? data['id'];
    final postId = id is int ? id : (id is String ? int.tryParse(id) : null);

    // Extract post slug
    final postSlug = data['post_slug'] as String?;

    return (postId, postSlug);
  }

  static String _encodePayload(Map<String, dynamic> data) =>
      data.entries.map((e) => '${e.key}=${e.value}').join('&');

  static Map<String, dynamic> _decodePayload(String payload) {
    return Map.fromEntries(
      payload.split('&').map((pair) {
        final parts = pair.split('=');
        return parts.length == 2 ? MapEntry(parts[0], parts[1]) : null;
      }).whereType<MapEntry<String, String>>(),
    );
  }

  static Future<void> _logFcmToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) debugPrint('FCM Token: $token');
  }

  static void _onTokenRefresh(String token) {
    debugPrint('FCM Token refreshed: $token');
    // TODO: Send to backend if needed
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Entry Point
// ─────────────────────────────────────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure system UI early for dark status bar icons
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Android: dark icons
      statusBarBrightness: Brightness.light, // iOS: dark icons (inverted)
    ),
  );

  await Firebase.initializeApp();
  await NotificationService.initialize();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  _setupDeepLinking();

  runApp(const RestartWidget(child: NaqshApp()));
}

void _setupDeepLinking() {
  deepLinkService.onLinkReceived = (Uri uri) {
    debugPrint('🔗 Deep link: $uri');

    final postId = DeepLinkService.getPostIdFromLink(uri);
    final postSlug = DeepLinkService.getPostSlugFromLink(uri);

    Future.delayed(const Duration(milliseconds: 400), () {
      DeepLinkNavigator.navigateToPost(postId: postId, postSlug: postSlug);
    });
  };

  deepLinkService.initialize();
}

// ─────────────────────────────────────────────────────────────────────────────
// Restart Widget (for logout refresh)
// ─────────────────────────────────────────────────────────────────────────────

class RestartWidget extends StatefulWidget {
  final Widget child;

  const RestartWidget({super.key, required this.child});

  static void restartApp(BuildContext context) {
    context.findAncestorStateOfType<_RestartWidgetState>()?.restartApp();
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

class _RestartWidgetState extends State<RestartWidget> {
  Key _key = UniqueKey();

  void restartApp() {
    setState(() {
      _key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// App Widget
// ─────────────────────────────────────────────────────────────────────────────

class NaqshApp extends StatefulWidget {
  const NaqshApp({super.key});

  @override
  State<NaqshApp> createState() => _NaqshAppState();
}

class _NaqshAppState extends State<NaqshApp> {
  @override
  void dispose() {
    deepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => UserBloc()),
        BlocProvider(create: (_) => PostsBloc()),
        BlocProvider(
          create: (_) => AdvertisementsBloc()..add(OnFetchAdsEvent()),
        ),
        BlocProvider(create: (_) => NotificationsBloc()),
        BlocProvider(create: (_) => PollsBloc()),
      ],
      child: MaterialApp(
        navigatorKey: DeepLinkNavigator.navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Naqsh',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: ColorsFrave.primaryColor,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark, // Android: dark icons
              statusBarBrightness: Brightness.light, // iOS: dark icons
            ),
          ),
        ),
        home: const CheckingLoginScreen(),
      ),
    );
  }
}
