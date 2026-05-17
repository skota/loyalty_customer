import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltycustomer/firebase_options.dart';
import 'package:loyaltycustomer/pages/home/home_page.dart';
import 'package:loyaltycustomer/pages/purchases/purchases_page.dart';
import 'package:loyaltycustomer/pages/qr/result.dart';
import 'package:loyaltycustomer/pages/qr/scan.dart';
import 'package:loyaltycustomer/pages/settings/settings_page.dart';
import 'package:loyaltycustomer/pages/qr/qr_display_page.dart';
import 'package:loyaltycustomer/pages/survey/survey_page.dart';
import 'package:loyaltycustomer/pages/survey/survey_submitted_page.dart';
import 'package:loyaltycustomer/utils.dart';

// 1. Global Navigation Key to navigate without BuildContext
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
late final GoRouter _router;

// 2. Define the Android Channel
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'survey_channel',
  'Survey Notifications',
  description: 'Notifications for new surveys',
  importance: Importance.max,
);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Background message handler (Required for Firebase)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Set background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // 3. Initialize Local Notifications
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: DarwinInitializationSettings(),
  );

  await flutterLocalNotificationsPlugin.initialize(
    settings: initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      debugPrint(
        'Notification clicked with id: ${response.id}, payload: ${response.payload}',
      );
      // Handle click when app is in foreground/background
      if (response.payload != null) {
        debugPrint('Notification clicked with payload: ${response.payload}');
        try {
          _router.push('/survey/${response.payload}');
        } catch (e) {
          debugPrint('Error navigating from notification: $e');
        }
      }
    },
  );

  // 4. Create the Android Channel
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  // 5. Set iOS Foreground options
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  runApp(const LoyaltyApp());
}

class LoyaltyApp extends StatefulWidget {
  const LoyaltyApp({super.key});

  @override
  State<LoyaltyApp> createState() => _LoyaltyAppState();
}

class _LoyaltyAppState extends State<LoyaltyApp> {
  bool _loading = true;
  late String deviceId;

  @override
  void initState() {
    super.initState();
    loadDeviceId();
    refreshDeviceToken();

    // Listen for Foreground FCM messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;
      debugPrint(
        "Received FCM message: ${message.messageId}, data: ${message.data}",
      );
      if (notification != null && android != null) {
        flutterLocalNotificationsPlugin.show(
          id: notification.hashCode,
          title: notification.title,
          body: notification.body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              icon: android.smallIcon,
            ),
          ),
          // Send the survey_id as the payload
          payload: message.data['survey_id'],
        );
      }
    });
  }

  void refreshDeviceToken() async {
    debugPrint("inside refreshDeviceToken");
    await getAndMonitorDeviceToken();
  }

  void loadDeviceId() async {
    deviceId = await maybeGenerateDeviceID();
    setState(() {
      deviceId = deviceId;
    });
    _initApp();
  }

  Future<void> _initApp() async {
    _router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/home',
      routes: [
        // ShellRoute to hold bottom nav — the child will be overlaid with the bottom nav
        ShellRoute(
          builder: (context, state, child) {
            return AppScaffold(child: child);
          },
          routes: [
            // top-level home route
            GoRoute(
              path: '/home',
              builder: (context, state) =>
                  HomePage(key: state.pageKey, deviceId: deviceId),
              routes: [
                GoRoute(
                  path: '/purchases',
                  builder: (context, state) =>
                      PurchasesPage(deviceId: deviceId),
                ),
                //  d
                GoRoute(
                  path: '/settings',
                  builder: (context, state) => const SettingsPage(),
                  routes: [
                    GoRoute(
                      path: 'qr',
                      builder: (context, state) {
                        final extra = state.extra as Map<String, dynamic>?;
                        return QrDisplayPage(
                          deviceId: extra?['deviceId'] ?? '',
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        GoRoute(path: '/scan', builder: (context, state) => const ScanPage()),
        GoRoute(
          path: '/result/:loyaltyProgramId',
          builder: (context, state) {
            final loyaltyProgramId = state.pathParameters['loyaltyProgramId']!;
            final extra = state.extra as Map<String, dynamic>?;
            return ResultsPage(
              loyaltyProgramId: loyaltyProgramId,
              deviceId: extra?['deviceId'] ?? '',
            );
          },
        ),
        GoRoute(
          path: '/survey/:surveyId',
          builder: (context, state) {
            final surveyId = state.pathParameters['surveyId']!;
            return SurveyPage(surveyId: surveyId, deviceId: deviceId);
          },
        ),
        GoRoute(
          path: '/survey-submitted',
          builder: (context, state) => const SurveySubmittedPage(),
        ),
      ],
    );

    setState(() => _loading = false);

    // Handle click if app was in background (but not terminated)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data['survey_id'] != null) {
        String surveyId = message.data['survey_id'];
        _router.push('/survey/$surveyId');
      }
    });

    // Handle click if app was completely terminated (FCM)
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null && message.data['survey_id'] != null) {
        String surveyId = message.data['survey_id'];
        _router.push('/survey/$surveyId');
      }
    });

    // Handle click if app was completely terminated (Local Notification)
    flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails().then((
      details,
    ) {
      if (details != null &&
          details.didNotificationLaunchApp &&
          details.notificationResponse?.payload != null) {
        String surveyId = details.notificationResponse!.payload!;
        _router.push('/survey/$surveyId');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Loyalty',
      routerConfig: _router,
    );
  }
}

// AppScaffold: overlays a BottomNavigationBar on top of 'child' so it is always visible.
class AppScaffold extends StatefulWidget {
  final Widget child;

  const AppScaffold({super.key, required this.child});

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  // [ADDED] Helper methods restored and simplified
  static const tabs = ['/home', '/home/purchases', '/home/settings'];

  void _onItemTapped(int index) {
    context.go(tabs[index]);
  }

  int _indexFromLocation(String location) {
    final idx = tabs.indexWhere((t) => location.startsWith(t));
    return idx == -1 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    // [MODIFIED] Using GoRouterState to determine the current index from the route.
    // This avoids the need for manual tracking and post-frame callbacks.
    final GoRouterState state = GoRouterState.of(context);
    final String location = state.uri.toString();
    final int selectedIndex = _indexFromLocation(location);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: kBottomNavigationBarHeight),
          child: widget.child,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.money), label: 'Purchases'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
