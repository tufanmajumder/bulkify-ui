import 'package:admin_app/views/order_details_screen.dart';
import 'package:admin_app/views/order_list_screen.dart';
import 'package:admin_app/views/payment_details_screen.dart';
import 'package:admin_app/views/payment_list_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'views/login_screen.dart';
import 'views/user_profile_screen.dart';
import 'views/users_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

// Must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("Background message: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    // Register background handler on non-web platforms
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    }

    // Initialize notifications
    await NotificationService.init();
  } catch (e, stack) {
    debugPrint("Firebase initialization note: $e\n$stack");
  }

  runApp(const BulkifyAdminApp());
}

class NotificationService {
  static Future<void> init() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Request permission (required on iOS, Android 13+, and Web)
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      print('Notification Permission: ${settings.authorizationStatus}');

      // Get token
      String? token;
      try {
        if (kIsWeb) {
          // Pass your VAPID public key here
          token = await messaging.getToken(
            vapidKey:
                "BBxBoGbI3_6CqiCjbvElWawctJa7lbXEzfvXon1UStflnpnR72nsEnuPRSjMNyS3OP5g9m1gfQWk9X5p8aMyz_g",
          );
        } else {
          token = await messaging.getToken();
        }
        print("FCM Token: $token");
      } catch (tokenErr) {
        print("Could not retrieve FCM token: $tokenErr");
      }

      // Send this token to your backend and store it against the user

      // Token refresh
      messaging.onTokenRefresh.listen((newToken) {
        print("FCM Token refreshed: $newToken");
        // Update token on your server
      });

      // Foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("Foreground message received: notification=${message.notification?.title}, data=${message.data}");

        final String title = message.notification?.title ??
            message.data['title'] ??
            (message.data['state'] == 'picked_up'
                ? 'Order Picked Up'
                : 'Order Update');

        final String body = message.notification?.body ??
            message.data['body'] ??
            message.data['message'] ??
            (message.data.containsKey('ordernumber')
                ? 'Order #${message.data['ordernumber']} has been picked up by the driver.'
                : 'The driver has confirmed pickup.');

        Get.snackbar(
          title,
          body,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.white,
          colorText: const Color(0xFF1E293B),
          margin: const EdgeInsets.all(16),
          borderRadius: 8,
          icon: const Icon(
            Icons.delivery_dining,
            color: Color(0xFF10B981),
            size: 28,
          ),
          boxShadows: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          duration: const Duration(seconds: 5),
        );
      });

      // When user taps notification (app in background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print("Notification tapped: ${message.data}");
        if (message.data.containsKey('orderKey') ||
            message.data.containsKey('orderId')) {
          final orderKey = (message.data['orderKey'] ?? message.data['orderId'])
              .toString();
          if (orderKey.isNotEmpty) {
            Get.toNamed('/order-details', arguments: {'orderKey': orderKey});
          }
        }
      });

      // App opened from terminated state
      RemoteMessage? initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        print("App opened from terminated notification: ${initialMessage.data}");
        if (initialMessage.data.containsKey('orderKey') ||
            initialMessage.data.containsKey('orderId')) {
          final orderKey =
              (initialMessage.data['orderKey'] ?? initialMessage.data['orderId'])
                  .toString();
          if (orderKey.isNotEmpty) {
            Get.toNamed('/order-details', arguments: {'orderKey': orderKey});
          }
        }
      }
    } catch (e, stack) {
      print("NotificationService.init() error: $e\n$stack");
    }
  }
}

class BulkifyAdminApp extends StatelessWidget {
  const BulkifyAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Bulkify Click',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Public Sans',
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFCF4340),
          primary: const Color(0xFFCF4340),
        ),
      ),
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/', page: () => const UsersScreen()),
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/users', page: () => const UsersScreen()),
        GetPage(
          name: '/UserProfileScreen',
          page: () => const UserProfileScreen(),
        ),
        GetPage(name: '/user-profile', page: () => const UserProfileScreen()),
        GetPage(name: '/orders', page: () => const OrderListScreen()),
        GetPage(name: '/order-details', page: () => const OrderDetailsScreen()),
        GetPage(
          name: '/payment-details',
          page: () => const PaymentDetailsScreen(),
        ),
        GetPage(name: '/payments', page: () => const PaymentListScreen()),
      ],
    );
  }
}
