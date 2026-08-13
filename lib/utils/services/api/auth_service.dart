import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:esderp/constants/api_path.dart';

class AuthServices {
  AuthServices._();
  static final AuthServices _instance = AuthServices._();
  static AuthServices get instance => _instance;

  // ---------------------------------------------------------------
  // POST api/v1/auth/login  (public — no token needed)
  // ---------------------------------------------------------------
  /// [identifier] — username OR email accepted by backend
  /// [pass]       — plain-text password
  ///
  /// Returns: { "code": 200, "data": { "status", "message", "data": { token, expires_at, user } } }
  Future<Map<String, dynamic>> loginFromApi(
      String identifier, String pass) async {
    final String url = baseUrl + loginPath; // e.g. "/api/v1/auth/login"
    final payload = {
      "login": identifier, // backend field is "login"
      "password": pass,
    };
    try {
      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode(payload),
        headers: {"Content-Type": "application/json"},
      );
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      print("login response: $responseData");
      return {"code": response.statusCode, "data": responseData};
    } catch (e) {
      print("loginFromApi error: $e");
      rethrow;
    }
  }

  // ---------------------------------------------------------------
  // POST api/v1/auth/logout  (protected — Bearer token required)
  // ---------------------------------------------------------------
  /// [token]      — current Bearer token stored in GetStorage
  /// [allDevices] — pass true to revoke ALL tokens for this user
  ///
  /// Returns: { "code": 200, "data": { "status", "message", "data": null } }
  Future<Map<String, dynamic>> logoutFromApi(
      String token, {bool allDevices = false}) async {
    final String url = baseUrl + logoutPath; // e.g. "/api/v1/auth/logout"
    try {
      final response = await http.post(
        Uri.parse(url),
        body: jsonEncode({"all_devices": allDevices}),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      print("logout response: $responseData");
      return {"code": response.statusCode, "data": responseData};
    } catch (e) {
      print("logoutFromApi error: $e");
      rethrow;
    }
  }

  // ---------------------------------------------------------------
  // GET api/v1/auth/me  (protected — Bearer token required)
  // ---------------------------------------------------------------
  /// Fetches the currently authenticated user's full profile.
  ///
  /// Returns: { "code": 200, "data": { "status", "message", "data": { user fields } } }
  Future<Map<String, dynamic>> getMeFromApi(String token) async {
    final String url = baseUrl + mePath; // e.g. "/api/v1/auth/me"
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      print("me response: $responseData");
      return {"code": response.statusCode, "data": responseData};
    } catch (e) {
      print("getMeFromApi error: $e");
      rethrow;
    }
  }

  // ---------------------------------------------------------------
  // POST api/v1/auth/refresh  (protected — Bearer token required)
  // ---------------------------------------------------------------
  /// Revokes the current token and issues a fresh one.
  /// Call before token expires to keep the user logged in silently.
  ///
  /// Returns: { "code": 200, "data": { "status", "message", "data": { token, expires_at } } }
  Future<Map<String, dynamic>> refreshTokenFromApi(String token) async {
    final String url = baseUrl + refreshPath; // e.g. "/api/v1/auth/refresh"
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      print("refresh response: $responseData");
      return {"code": response.statusCode, "data": responseData};
    } catch (e) {
      print("refreshTokenFromApi error: $e");
      rethrow;
    }
  }
}

