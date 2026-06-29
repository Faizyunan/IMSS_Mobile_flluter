import 'package:flutter/material.dart';
import 'package:imssmobile/views/home-page.dart';
import 'package:imssmobile/views/presensi-home.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart'; // Import Firebase Core
import 'package:imssmobile/views/cuti-page.dart';
import 'package:imssmobile/views/login-page.dart';
import 'package:imssmobile/views/presensi-page.dart';
import 'package:imssmobile/views/splash-screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('On background message: ${message.messageId}');
  // Tampilkan notifikasi atau simpan data sesuai kebutuhan
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale untuk 'id_ID'
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // Sesuaikan dengan konfigurasi Anda
  );

  // Inisialisasi Firebase Messaging dan set handler untuk background
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Menangani notifikasi saat aplikasi dalam keadaan foreground
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('On message: ${message.notification?.title}');

    // Jika ingin menampilkan dialog, bisa menggunakan showDialog atau SnackBar
    if (message.notification != null) {
      showDialog(
        context: navigatorKey.currentContext!,
        builder: (_) => AlertDialog(
          title: Text(message.notification!.title ?? 'No Title'),
          content: Text(message.notification!.body ?? 'No Body'),
        ),
      );
    }
  });

  runApp(MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginPage(),
        '/presensi': (context) => PresensiPage(),
        '/cuti': (context) => CutiPage(),
      },
    );
  }
}
