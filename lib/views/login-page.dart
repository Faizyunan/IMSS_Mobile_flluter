import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:imssmobile/views/home-page.dart';
import 'package:http/http.dart' as myHttp;
import 'package:imssmobile/models/login-response.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imssmobile/util/constants.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  TextEditingController nipController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _requestNotificationPermission();
  }

  Future<void> _requestNotificationPermission() async {
    final SharedPreferences prefs = await _prefs;
    final bool? notificationPermissionRequested = prefs.getBool('notification_permission_requested');

    if (notificationPermissionRequested == null || !notificationPermissionRequested) {
      final status = await Permission.notification.request();
      if (status.isGranted) {
        print('Notification permission granted');
        // Save the permission request status
        prefs.setBool('notification_permission_requested', true);
      } else {
        print('Notification permission denied');
      }
    }
  }

  Future<void> _saveFcmTokenToPrefs(String token) async {
    final SharedPreferences pref = await _prefs;
    pref.setString("fcm_token", token);
  }

  Future<bool> checkInternetConnection() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    return connectivityResult != ConnectivityResult.none;
  }

  Future login(String nip, String password) async {
    if (nip.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("NIP dan Password harus diisi")));
      return;
    }

    if (!await checkInternetConnection()) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Tidak ada koneksi internet")));
      return;
    }

    constants.showLoadingDialog(context); // Show loading dialog

    try {
      Map<String, String> body = {"nip": nip, "password": password};
      var response = await myHttp.post(
        Uri.parse('${constants.urlLogin}/api/login'),
        body: body,
      );

      if (response.statusCode == 200) {
        // Parse response
        LoginResponseModel loginResponseModel =
        LoginResponseModel.fromJson(json.decode(response.body));

        // Simpan data user
        await saveUser(
          loginResponseModel.data.id,
          loginResponseModel.data.name,
          loginResponseModel.data.email,
          loginResponseModel.data.divisi,
          loginResponseModel.data.departemen,
          loginResponseModel.data.bagian,
          loginResponseModel.data.nip,
          loginResponseModel.data.jabatan,
          loginResponseModel.data.penempatan,
          loginResponseModel.data.status,
          loginResponseModel.data.noTelp,
          loginResponseModel.data.fotoProfil,
          loginResponseModel.data.token,
        );

        // Ambil token FCM dan simpan ke database
        String? fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null) {
          await saveFcmToken(loginResponseModel.data.token, fcmToken);
        }

        Navigator.of(context).pop(); // Close loading dialog
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomePage()),
              (Route<dynamic> route) => false,
        );
      } else {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Login gagal, status code: ${response.statusCode}")));
      }
    } catch (error) {
      Navigator.of(context).pop(); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Terjadi kesalahan: ${error.toString()}")));
    }
  }

  Future<void> saveUser(id, name, email, divisi, departemen, bagian, nip, jabatan, penempatan, status,
      noTelp, fotoProfil, token) async {
    try {
      final SharedPreferences pref = await _prefs;
      pref.setString("id", id.toString());
      pref.setString("name", name);
      pref.setString("email", email);
      pref.setString("divisi", divisi);
      pref.setString("departemen", departemen);
      pref.setString("bagian", bagian);
      pref.setString("nip", nip);
      pref.setString("jabatan", jabatan);
      pref.setString("penempatan", penempatan);
      pref.setString("status", status);
      pref.setString("noTelp", noTelp);
      pref.setString(
          "photoUrl", "${constants.urlStorage}/storage/foto_profil/$fotoProfil");
      pref.setString("token", token);
    } catch (err) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err.toString())));
    }
  }

  Future<void> saveFcmToken(String authToken, String fcmToken) async {
    var url = Uri.parse('${constants.url}/api/save-token');
    var response = await myHttp.post(
      url,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode(<String, String>{
        'fcm_token': fcmToken,
      }),
    );

    if (response.statusCode == 200) {
      print('FCM Token saved successfully');
    } else {
      print('Failed to save FCM Token');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Image.asset(
                    'assets/icons/app_icon.png',
                    width: 100,
                    height: 100,
                  ),
                  SizedBox(height: 30.0),
                  Padding(
                    padding: const EdgeInsets.only(left: 24.0),
                    child: Text(
                      'Login',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.0),
                  TextField(
                    controller: nipController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'NIP',
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  SizedBox(height: 20.0),
                  TextField(
                    controller: passwordController,
                    obscureText: _obscureText,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureText
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureText = !_obscureText;
                          });
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: 20.0),
                  ElevatedButton(
                    onPressed: () {
                      login(nipController.text, passwordController.text);
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.red,
                    ),
                    child: Text('Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
