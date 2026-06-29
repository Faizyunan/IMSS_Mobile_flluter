import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:imssmobile/views/home-page.dart';
import 'package:imssmobile/models/save-presensi-response.dart';
import 'package:imssmobile/views/person-profile-painter.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imssmobile/util/constants.dart';
import 'package:http/http.dart' as myHttp;
import 'package:ntp/ntp.dart'; // Import paket NTP

class PresensiCapturePage extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String jenisPresensi;

  const PresensiCapturePage({
    Key? key,
    required this.latitude,
    required this.longitude,
    required this.jenisPresensi,
  }) : super(key: key);

  @override
  State<PresensiCapturePage> createState() => _PresensiCapturePageState();
}

class _PresensiCapturePageState extends State<PresensiCapturePage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  late double _latitude;
  late double _longitude;
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  late Future<String> _token;

  @override
  void initState() {
    super.initState();
    _initializeControllerFuture = _initializeCamera();
    _latitude = widget.latitude;
    _longitude = widget.longitude;
    _token = _prefs.then((SharedPreferences prefs) {
      return prefs.getString("token") ?? "";
    });
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );
      _controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await _controller.initialize();
      setState(() {}); // Memperbarui tampilan setelah kamera diinisialisasi
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    try {
      await _initializeControllerFuture;
      final image = await _controller.takePicture();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DisplayPictureScreen(
            imagePath: image.path,
            latitude: _latitude,
            longitude: _longitude,
            token: _token,
            jenisPresensi: widget.jenisPresensi,
            parentContext: context,
          ),
        ),
      );
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Foto Presensi",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (_controller != null && _controller.value.isInitialized) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  CameraPreview(_controller), // Tampilan kamera depan
                  CustomPaint(
                    size: Size.infinite,
                    painter: PersonProfilePainter(),
                  ),
                ],
              );
            } else {
              return Center(child: Text('Error initializing camera'));
            }
          } else {
            return Center(
              child: CircularProgressIndicator(),
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _takePicture,
        child: Icon(Icons.camera_alt),
        backgroundColor: Colors.red[400],
        foregroundColor: Colors.white, // Warna ikon menjadi putih
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

Future savePresensi(BuildContext context, double latitude, double longitude,
    String imagePath, Future<String> token, String jenis) async {
  constants.showLoadingDialog(context); // Tampilkan loading dialog

  try {
    // Periksa apakah file gambar ada
    var imageFile = File(imagePath);
    if (!await imageFile.exists()) {
      throw Exception("File tidak ditemukan");
    }

    // Baca file gambar sebagai byte
    var bytes = await imageFile.readAsBytes();
    Uint8List imageBytes = Uint8List.fromList(bytes);

    // Buat multipart request
    var request = myHttp.MultipartRequest(
        'POST', Uri.parse('${constants.url}/api/save-presensi'));

    // Tambahkan field yang diperlukan
    request.fields['latitude'] = latitude.toString();
    request.fields['longitude'] = longitude.toString();
    request.fields['jenis'] = jenis;

    // Tambahkan file foto
    request.files.add(myHttp.MultipartFile.fromBytes('foto', imageBytes,
        filename: 'photo.jpg'));

    // Ambil token
    var tokenValue = await token;
    request.headers['Authorization'] = 'Bearer $tokenValue';
    request.headers['Content-Type'] = 'multipart/form-data';

    // Log request
    print('Image path: $imagePath');
    print('Latitude: $latitude');
    print('Longitude: $longitude');
    print('Jenis Presensi: $jenis');
    print('Token: $tokenValue');

    // Kirim request
    var response = await myHttp.Response.fromStream(await request.send());

    // Log response
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    // Hentikan loading
    Navigator.of(context, rootNavigator:true).pop();

    // Parsing response
    var responseJson = json.decode(response.body);
    String message = responseJson['message'] ?? "Terjadi kesalahan.";

    // Tampilkan pesan dari server
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

    // Redirect ke Home
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => HomePage()),
          (Route<dynamic> route) => false,
    );
  } catch (e) {
    // Hentikan loading jika terjadi error
    Navigator.pop(context);
    print('Error: $e');

    // Tampilkan pesan error
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$e')));

    // Tetap kembali ke Home meskipun terjadi error
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => HomePage()),
          (Route<dynamic> route) => false,
    );
  }
}

class DisplayPictureScreen extends StatefulWidget {
  final String imagePath;
  final double latitude;
  final double longitude;
  final Future<String> token;
  final BuildContext parentContext;
  final jenisPresensi;

  const DisplayPictureScreen(
      {Key? key,
      required this.imagePath,
      required this.latitude,
      required this.longitude,
      required this.token,
      required this.parentContext,
      required this.jenisPresensi})
      : super(key: key);

  @override
  _DisplayPictureScreenState createState() => _DisplayPictureScreenState();
}

class _DisplayPictureScreenState extends State<DisplayPictureScreen> {
  late Future<File> _imageFile;
  String? _photoUrl;
  late Stream<DateTime> _dateTimeStream;
  late DateTime _serverTime;
  late StreamController<DateTime> _timeStreamController;
  late Timer _timer; // Timer untuk memperbarui waktu setiap detik

  @override
  void initState() {
    super.initState();
    _imageFile = _loadImage();
    _loadUserInfo();
    _timeStreamController = StreamController<DateTime>();
    _dateTimeStream = _timeStreamController.stream;
    _fetchTimeFromNTP();
    _startTimer(); // Memulai timer
  }

  @override
  void dispose() {
    _timer.cancel(); // Membatalkan timer saat widget dibuang
    _timeStreamController.close(); // Menutup StreamController
    super.dispose();
  }

  Future<void> _fetchTimeFromNTP() async {
    try {
      DateTime serverTime = await NTP.now();
      setState(() {
        _serverTime = serverTime;
        _timeStreamController.add(_serverTime); // Update stream with new time
      });
    } catch (e) {
      print('Error fetching time from NTP: $e');
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _serverTime = _serverTime.add(Duration(seconds: 1));
        _timeStreamController.add(_serverTime); // Update stream with new time
      });
    });
  }

  Future<File> _loadImage() async {
    // Simulate some delay
    await Future.delayed(Duration(seconds: 2));
    return File(widget.imagePath);
  }

  void _loadUserInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _photoUrl = prefs.getString('photoUrl');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Konfirmasi Presensi",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 20),
              FutureBuilder<File>(
                future: _imageFile,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error loading image'));
                  } else {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Foto Presensi',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Container(
                                    width:
                                        MediaQuery.of(context).size.width / 2,
                                    height:
                                        MediaQuery.of(context).size.width / 1.3,
                                    padding: const EdgeInsets.all(8.0),
                                    child: Transform.scale(
                                      scale: 1.0,
                                      child: Transform(
                                        alignment: Alignment.topCenter,
                                        transform: Matrix4.rotationY(math.pi),
                                        child: AspectRatio(
                                          aspectRatio: 1.0,
                                          child: Image.file(
                                            snapshot.data!,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Foto Referensi',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  _photoUrl != null
                                      ? Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              2,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              1.3,
                                          padding: const EdgeInsets.all(8.0),
                                          child: AspectRatio(
                                            aspectRatio: 1.0,
                                            child: Transform(
                                              alignment: Alignment.center,
                                              transform:
                                                  Matrix4.rotationY(math.pi),
                                              // Membalikkan gambar secara horizontal
                                              child: Image.network(
                                                _photoUrl!,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        )
                                      : Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              2,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .width /
                                              1.3,
                                        )
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 40),
                        Text(
                          'Waktu Presensi',
                          // Teks baru di atas tampilan waktu
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        StreamBuilder<DateTime>(
                          stream: _dateTimeStream,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return SizedBox(); // Return an empty container while waiting
                            } else {
                              String formattedTime =
                                  DateFormat('HH:mm:ss').format(snapshot.data!);
                              return Text(
                                formattedTime,
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold),
                              );
                            }
                          },
                        ),
                        SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            savePresensi(
                              context,
                              widget.latitude,
                              widget.longitude,
                              widget.imagePath,
                              widget.token,
                              widget.jenisPresensi,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.red,
                          ),
                          child: Text('Simpan Presensi'),
                        ),
                      ],
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
