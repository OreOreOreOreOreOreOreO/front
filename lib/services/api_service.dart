import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Django 백엔드 URL
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  
  // 회원가입
  static Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String passwordConfirm,
    required String email,
    required int age,
    required String region,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/accounts/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'password_confirm': passwordConfirm,
          'email': email,
          'age': age,
          'region': region,
        }),
      );
      
      if (response.statusCode == 201) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        // 토큰 저장
        await _saveToken(data['token']);
        return {'success': true, 'data': data};
      } else {
        final error = jsonDecode(utf8.decode(response.bodyBytes));
        return {'success': false, 'error': error};
      }
    } catch (e) {
      return {'success': false, 'error': '서버 연결 실패: $e'};
    }
  }
  
  // 로그인
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/accounts/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        // 토큰 저장
        await _saveToken(data['token']);
        return {'success': true, 'data': data};
      } else {
        final error = jsonDecode(utf8.decode(response.bodyBytes));
        return {'success': false, 'error': error};
      }
    } catch (e) {
      return {'success': false, 'error': '서버 연결 실패: $e'};
    }
  }
  
  // 로그아웃
  static Future<bool> logout() async {
    try {
      final token = await _getToken();
      if (token == null) return false;
      
      final response = await http.post(
        Uri.parse('$baseUrl/accounts/logout/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Token $token',
        },
      );
      
      if (response.statusCode == 200) {
        await _removeToken();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  
  // 사용자 정보 조회
  static Future<Map<String, dynamic>?> getUserInfo() async {
    try {
      final token = await _getToken();
      if (token == null) return null;
      
      final response = await http.get(
        Uri.parse('$baseUrl/accounts/user/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Token $token',
        },
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  // 토큰 저장
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }
  
  // 토큰 가져오기
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }
  
  // 토큰 삭제
  static Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
  
  // 로그인 상태 확인
  static Future<bool> isLoggedIn() async {
    final token = await _getToken();
    return token != null;
  }
}