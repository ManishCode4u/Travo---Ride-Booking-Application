import 'dart:convert';
import 'package:travo_flutter/services/api_service.dart';
import 'package:travo_flutter/utils/storage.dart';

class AuthService {
  Future<bool> sendOtp(String phone) async {
    try {
      final response = await ApiService.post('/auth/send-otp', {'phone': phone});
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
      final resData = jsonDecode(response.body);
      throw Exception(resData['message'] ?? 'Failed to send OTP');
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    try {
      final response = await ApiService.post('/auth/verify-otp', {
        'phone': phone,
        'otp': otp
      });
      final resData = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        final token = resData['data']['token'] as String;
        final user = resData['data']['user'] as Map<String, dynamic>;
        
        await StorageHelper.saveToken(token);
        await StorageHelper.saveUserId(user['_id'] ?? '');
        
        final isNewUser = user['name'] == null || user['name'].toString().trim().isEmpty;
        return {'success': true, 'isNewUser': isNewUser};
      }
      throw Exception(resData['message'] ?? 'Invalid OTP');
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> updateName(String name) async {
    try {
      final response = await ApiService.put('/auth/update-name', {'name': name});
      if (response.statusCode == 200) {
        return true;
      }
      final resData = jsonDecode(response.body);
      throw Exception(resData['message'] ?? 'Failed to update name');
    } catch (e) {
      rethrow;
    }
  }
}
