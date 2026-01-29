import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'app_config/routes.dart';
import 'features/home_screen/view/true_caller_overlay.dart';
import 'firebase_options.dart';

// -----------------------------------------------------------------------------
// Background Message Handler
// -----------------------------------------------------------------------------
// This function must be a top-level function.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print('Handling a background message: ${message.messageId}');
}

// -----------------------------------------------------------------------------
// Local Notifications Initialization
// -----------------------------------------------------------------------------
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> _initLocalNotifications() async {
  // For Android, reference your PNG icon by using the resource name (without file extension)
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/launcher_icon');

  // For iOS, request permissions.
  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) async {
      print('Notification tapped: ${response.payload}');
      // Handle notification tap if needed.
    },
  );
}

// -----------------------------------------------------------------------------
// main()
// -----------------------------------------------------------------------------
// -----------------------------------------------------------------------------
// main()
// -----------------------------------------------------------------------------

void main() async {
  runZonedGuarded<Future<void>>(() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();

      // Initialize Firebase.
      await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform);

      // Set up the background message handler.
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);

      // Initialize local notifications.
      await _initLocalNotifications();
    } catch (e, stack) {
      print("Initialization failed: $e");
      runApp(MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.red,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "CRITICAL STARTUP ERROR:\n$e",
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ));
      return; // Stop further execution
    }

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      _showErrorDialog(details.exception.toString(), details.stack);
    };

    ErrorWidget.builder = (FlutterErrorDetails details) {
      return Material(
        color: Colors.transparent,
        child: Container(
          color: Colors.pink,
          padding: const EdgeInsets.all(8.0),
          alignment: Alignment.center,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.white, size: 48),
                const SizedBox(height: 8),
                const Text(
                  'Rendering Error',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(
                  details.exception.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    };

    runApp(const ProviderScope(child: MyApp()));
  }, (error, stack) {
    print('Caught error in runZonedGuarded: $error');
    _showErrorDialog(error.toString(), stack);
  });
}

void _showErrorDialog(String error, StackTrace? stack) {
  // Use a microtask to ensure the context is likely available or wait a brief moment
  // However, obtaining a context globally requires a navigatorKey.
  // We will attach a navigatorKey to the MaterialApp in MyApp.

  if (navigatorKey.currentContext != null) {
    showDialog(
      context: navigatorKey.currentContext!,
      builder: (context) {
        return AlertDialog(
          title: const Text('An Error Occurred'),
          content: SingleChildScrollView(
            child: Text('Error: $error\n\nStack: $stack'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  } else {
    print("Navigator context is null, cannot show error dialog.");
  }
}

// Optional: Overlay entry point (if used elsewhere)
@pragma("vm:entry-point")
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TrueCallerOverlay(),
    ),
  );
}

// -----------------------------------------------------------------------------
// MyApp Widget
// -----------------------------------------------------------------------------
class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final FirebaseMessaging _messaging;

  @override
  void initState() {
    super.initState();
    _messaging = FirebaseMessaging.instance;
    _requestNotificationPermissions();
    _configureForegroundMessageListener();
    _printFCMToken();
    _checkForInitialMessage();
    // Lock orientation to portrait.
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  // ---------------------------------------------------------------------------
  // Request notification permissions (mainly needed for iOS)
  // ---------------------------------------------------------------------------
  Future<void> _requestNotificationPermissions() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print('Notification permission status: ${settings.authorizationStatus}');
  }

  // ---------------------------------------------------------------------------
  // Print the FCM token (for debugging or sending to your server)
  // ---------------------------------------------------------------------------
  Future<void> _printFCMToken() async {
    String? token = await _messaging.getToken();
    print("FCM Token: $token");
    // You might want to send this token to your backend server.
  }

  // ---------------------------------------------------------------------------
  // Listen for foreground messages and display a local notification.
  // ---------------------------------------------------------------------------
  void _configureForegroundMessageListener() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message received: ${message.messageId}');
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      if (notification != null && android != null) {
        // Define Android notification details.
        const AndroidNotificationDetails androidDetails =
            AndroidNotificationDetails(
          'default_channel', // Channel ID
          'Default Channel', // Channel Name
          channelDescription: 'This is the default notification channel',
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: DefaultStyleInformation(true, true),
        );

        // Define iOS notification details.
        const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

        // Create platform-specific notification details.
        const NotificationDetails platformDetails = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

        // Show the notification.
        flutterLocalNotificationsPlugin.show(
          notification.hashCode,
          notification.title,
          notification.body,
          platformDetails,
          payload: 'Default_Sound',
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification clicked: ${message.messageId}');
      // Handle navigation when a notification is tapped.
    });
  }

  // ---------------------------------------------------------------------------
  // Check if the app was opened from a terminated state via a notification.
  // ---------------------------------------------------------------------------
  Future<void> _checkForInitialMessage() async {
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      print(
          'App opened from terminated state via notification: ${initialMessage.messageId}');
      // Handle navigation or other logic.
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Grow Profile',
          routerConfig: routes,
          // Optionally, you can add localization delegates here if needed.
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        );
      },
    );
  }
}
