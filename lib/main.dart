import 'dart:convert';
import 'dart:ui';

import 'package:absensi/app/data/helper/notif_helper.dart';
import 'package:absensi/app/modules/login/controllers/login_controller.dart';
import 'package:absensi/app/modules/shared/global_bg.dart';
import 'package:circular_theme_reveal/circular_theme_reveal.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

// import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:month_year_picker/month_year_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/data/helper/error_logger.dart';
import 'app/data/helper/navigator_helper.dart';
import 'app/data/helper/preload_image.dart';
import 'app/data/model/login_model.dart';
import 'app/data/theme_controller.dart';
import 'app/routes/app_pages.dart';
import 'app/services/service_api.dart';
import 'firebase_options.dart';
import 'root_view.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final pref = await SharedPreferences.getInstance();
  final currentUserId = Data.fromJson(
    jsonDecode(pref.getString('userDataLogin')!),
  );

  final targetUserId = message.data['target_user_id'];

  if (targetUserId != currentUserId.id) {
    // debugPrint('SKIP NOTIFICATION');
    return;
  }

  await NotificationHelper.init();

  NotificationHelper.show(
    title: message.data['title'] ?? '',
    // body: message.data['body'] ?? '',
    name: message.data['nama'] ?? '',
    msg: message.data['msg'] ?? '',
    data: message.data,
  );
  // debugPrint("Background Message: ${message.messageId}");
}

RemoteMessage? pendingNotification;
bool notificationHandled = false;
Map<String, dynamic>? pendingLaunchPayload;
bool launchPayloadHandled = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "assets/.env");
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,

      systemNavigationBarColor: Color(0xFF18265E),
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  FlutterError.onError = (FlutterErrorDetails details) {
    Future.microtask(() {
      ErrorLogger.save('''
        TYPE: FLUTTER_FRAMEWORK

        TIME:
        ${DateTime.now()}

        EXCEPTION:
        ${details.exceptionAsString()}

        LIBRARY:
        ${details.library}

        CONTEXT:
        ${details.context}

        STACK:
        ${details.stack}
        ''', '');
    });

    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    Future.microtask(() {
      ErrorLogger.save('''
        TYPE: PLATFORM_ERROR

        TIME:
        ${DateTime.now()}

        ERROR:
        $error

        STACK:
        $stack
        ''', '');
    });

    return true;
  };

  ErrorWidget.builder = (details) {
    Future.microtask(() {
      ErrorLogger.save('''
        TYPE: ERROR_WIDGET

        TIME:
        ${DateTime.now()}

        EXCEPTION:
        ${details.exceptionAsString()}

        LIBRARY:
        ${details.library}

        CONTEXT:
        ${details.context}

        STACK:
        ${details.stack}
        ''', '');
    });

    return Material(
      color: Colors.red,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(
            details.exceptionAsString(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  };
  // print("STEP 1");
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Registrasi controller sebelum inisialisasi notifikasi.
  Get.put(LoginController(), permanent: true);
  final themeC = Get.put(ThemeController(), permanent: true);

  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  // iOS foreground notification
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  // print("STEP 2");
  await NotificationHelper.init(); // init notif on bg
  // print("STEP 3");
  try {
    pendingLaunchPayload = await NotificationHelper.getLaunchPayload();

    // print("PAYLOAD = $pendingLaunchPayload");
  } catch (e, s) {
    // print("ERROR PAYLOAD");
    // print(e);
    // print(s);
  }
  // debugPrint("NOTIF_DEBUG: MAIN PAYLOAD = $pendingLaunchPayload");
  // print("STEP 4");
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  RemoteMessage? initialMessage =
      await FirebaseMessaging.instance.getInitialMessage();

  if (initialMessage != null) {
    pendingNotification = initialMessage;
  }

  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    try {
      final loginC = Get.find<LoginController>();

      if (loginC.logUser.value.id != null) {
        await ServiceApi().saveFcmToken({
          "id_user": loginC.logUser.value.id,
          "token": newToken,
        });
      }
    } catch (_) {}
  });

  FirebaseMessaging.onMessage.listen((message) async {
    final targetUserId = message.data['target_user_id'];

    final loginC = Get.find<LoginController>();

    final currentUserId = loginC.logUser.value.id.toString();

    if (targetUserId != currentUserId) {
      // debugPrint("SKIP NOTIFICATION");
      return;
    }

    await NotificationHelper.show(
      title: message.data['title'] ?? '',
      name: message.data['nama'] ?? '',
      msg: message.data['msg'] ?? '',
      data: message.data,
    );

    // NotificationHelper.showNotifOpenedApp(message);
  });

  FirebaseMessaging.onMessageOpenedApp.listen((message) {
    // debugPrint("FCM OPENED");
    NotificationNavigation.handleNotificationRm(message);
  });
  await initializeDateFormatting('id_ID', "");

  runApp(
    Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: dotenv.env['APP_NAME'].toString(),

        theme: ThemeData(
          brightness: Brightness.light,
          useMaterial3: false,
          canvasColor: Colors.transparent,
          scaffoldBackgroundColor: Colors.transparent,
          fontFamily: 'Nunito',
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: ZoomPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
        ),

        darkTheme: ThemeData(
          brightness: Brightness.dark,
          useMaterial3: false,
          canvasColor: Colors.transparent,
          scaffoldBackgroundColor: Colors.transparent,
          fontFamily: 'Nunito',
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: ZoomPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
        ),

        themeMode: themeC.themeMode.value,

        home: const AppBackgroundPreloader(child: RootView()),
        localizationsDelegates: const [MonthYearPickerLocalizations.delegate],
        getPages: AppPages.routes,
        navigatorObservers: [FlutterSmartDialog.observer],
        builder: (context, child) {
          return GlobalBackground(
            child: CircularThemeRevealOverlay(
              child: FlutterSmartDialog.init()(context, child),
            ),
          );
        },
      ),
    ),
  );
}
