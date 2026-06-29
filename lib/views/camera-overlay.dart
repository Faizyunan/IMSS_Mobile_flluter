import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:imssmobile/views/person-profile-painter.dart';

class CameraOverlay extends StatefulWidget {
  @override
  _CameraOverlayState createState() => _CameraOverlayState();
}

class _CameraOverlayState extends State<CameraOverlay> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  List<CameraDescription>? cameras;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras != null && cameras!.isNotEmpty) {
        setState(() {
          _controller = CameraController(
            cameras!.firstWhere(
                  (camera) => camera.lensDirection == CameraLensDirection.front,
            ),
            ResolutionPreset.medium,
            enableAudio: false,
          );
          _initializeControllerFuture = _controller?.initialize();
        });
      } else {
        print('No cameras found');
      }
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Ambil Foto Wajah",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold, // Mengatur teks menjadi tebal (bold)
          ),
        ),
        backgroundColor: Colors.red[400],
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: _controller == null
          ? Center(
        child: Text('No camera available'),
      )
          : FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              children: [
                CameraPreview(_controller!), // Tampilan kamera depan
                CustomPaint(
                  size: Size.infinite,
                  painter: PersonProfilePainter(),
                ),
              ],
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else {
            return Center(
              child: CircularProgressIndicator(),
            );
          }
        },
      ),
      floatingActionButton: _controller == null
          ? null
          : FloatingActionButton(
        onPressed: () async {
          try {
            await _initializeControllerFuture;
            final image = await _controller!.takePicture();
            Navigator.pop(context, image.path); // Kembali dengan path gambar
          } catch (e) {
            print('Error taking picture: $e');
          }
        },
        child: Icon(Icons.camera_alt),
        backgroundColor: Colors.red[400],
        foregroundColor: Colors.white, // Warna ikon menjadi putih
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
