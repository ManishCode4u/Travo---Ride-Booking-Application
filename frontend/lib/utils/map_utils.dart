import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class MapUtils {
  /// Fetches the polyline coordinates between a pickup and dropoff point securely via Backend Proxy
  static Future<List<LatLng>> getRoutePolyline(LatLng pickup, LatLng drop) async {
    try {
      // Proxying to our secure Backend Route implementation
      final url = Uri.parse('http://localhost:5000/api/maps/directions?origin=${pickup.latitude},${pickup.longitude}&destination=${drop.latitude},${drop.longitude}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final pointsString = data['routes'][0]['overview_polyline']['points'];
          // Decode polyline string into LatLng list manually
          return decodePolyline(pointsString);
        } else {
          print("Backend Directions API Error: ${data['error_message'] ?? data['status']}");
        }
      } else {
        print("Backend Proxy Error: ${response.statusCode}");
      }
      return [];
    } catch (e) {
      print("Polyline Backend Proxy Exception: $e");
      return [];
    }
  }

  // Manual implementation of Google Maps Polyline string decoder
  static List<LatLng> decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng((lat / 1E5).toDouble(), (lng / 1E5).toDouble()));
    }
    return points;
  }
}
