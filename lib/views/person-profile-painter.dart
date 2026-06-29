import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PersonProfilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Buat layer baru agar efek transparansi bisa diterapkan dengan benar
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    // Gambar latar belakang hitam dengan opacity 90%
    Paint backgroundPaint = Paint()
      ..color = Colors.black.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

    // Buat path untuk lingkaran di tengah
    Path headPath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: size.width / 2.1, // Ukuran lingkaran
      ));

    // Gunakan BlendMode.dstOut untuk menghapus area lingkaran
    Paint clearPaint = Paint()
      ..blendMode = BlendMode.dstOut;

    canvas.drawPath(headPath, clearPaint);

    // Kembalikan layer
    canvas.restore();
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
