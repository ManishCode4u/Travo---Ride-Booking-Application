import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:typed_data';

class MarkerGenerator {
  /// Generates a highly polished Map Marker displaying a specific Icon and Color
  static Future<BitmapDescriptor> createVehicleMarker(IconData iconData, Color color) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final double size = 120.0; // Responsive marker scale

    // Draw shadow glow
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
    canvas.drawCircle(Offset(size / 2, size / 2 + 4), size / 2.2, shadowPaint);

    // Draw crisp white background circle
    final Paint bgPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2.2, bgPaint);

    // Draw the actual Material Icon centered inside
    TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(iconData.codePoint),
      style: TextStyle(
        fontSize: size / 1.8,
        fontFamily: iconData.fontFamily,
        package: iconData.fontPackage,
        color: color,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size - textPainter.width) / 2, (size - textPainter.height) / 2),
    );

    // Render out as bytes to plug directly into Google Maps
    final ui.Image image = await pictureRecorder.endRecording().toImage(size.toInt(), size.toInt());
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List uint8List = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(uint8List);
  }

  /// Loads and resizes a PNG asset for use as a Map Marker
  static Future<BitmapDescriptor> createMarkerFromAsset(String assetPath, int width) async {
    ByteData data = await rootBundle.load(assetPath);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    ByteData? markerBuffer = await fi.image.toByteData(format: ui.ImageByteFormat.png);
    try {
      return BitmapDescriptor.bytes(markerBuffer!.buffer.asUint8List());
    } catch (_) {
      return BitmapDescriptor.fromBytes(markerBuffer!.buffer.asUint8List());
    }
  }
}
