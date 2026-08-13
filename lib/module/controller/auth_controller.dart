import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:esderp/module/model/auth_error_model.dart';
import 'package:esderp/module/model/auth_model.dart';
import 'package:esderp/utils/services/api/auth_service.dart';

class AuthController extends GetxController {
  // ── Observables ───────────────────────────────────────────────
  var authLoading   = false.obs;
  var logoutLoading = false.obs;
  var meLoading     = false.obs;

  var token       = "".obs;
  var userId      = "".obs;
  var expiresAt   = "".obs;
  var errorMsg    = "".obs;

  var authModel      = AuthModel().obs;
  var authErrorModel = AuthErrorModel().obs;
  var isUserExists   = false.obs;

  final box = GetStorage();

  // ── Lifecycle ─────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    checkToken();
  }

  // ─────────────────────────────────────────────────────────────
  // LOGIN  — POST api/v1/auth/login
  // ─────────────────────────────────────────────────────────────
  Future<bool> userLogin({@required email, @required pass}) async {
    try {
      authLoading(true);
      final result = await AuthServices.instance.loginFromApi(email, pass);

      if (result['code'] == 200) {
        authModel.value = AuthModel.fromJson(result['data']);

        if (authModel.value.isSuccess && authModel.value.token != null) {
          // Persist to local storage
          box.write("token",      authModel.value.token);
          box.write("expires_at", authModel.value.expiresAt);
          box.write("id",         authModel.value.user?.id);
          box.write("auth_model", result['data']);

          checkToken();
          update();
          return true;
        } else {
          // Backend returned 200 but status != SUCCESS (shouldn't normally happen)
          errorMsg.value = authModel.value.message ?? "Login failed.";
          return false;
        }
      } else {
        // 401 / 403 — backend returned an error payload
        authErrorModel.value = AuthErrorModel.fromJson(result['data']);
        errorMsg.value = authErrorModel.value.message ?? "Invalid credentials.";
        update();
        return false;
      }
    } catch (e) {
      print("userLogin error: $e");
      rethrow;
    } finally {
      authLoading(false);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // LOGOUT  — POST api/v1/auth/logout
  // ─────────────────────────────────────────────────────────────
  /// [allDevices] — pass true to revoke tokens on all devices
  Future<bool> userLogout({bool allDevices = false}) async {
    try {
      logoutLoading(true);
      final currentToken = token.value;

      if (currentToken.isEmpty) {
        _clearSession();
        return true;
      }

      final result = await AuthServices.instance.logoutFromApi(
        currentToken,
        allDevices: allDevices,
      );

      // Clear local session regardless of server response
      _clearSession();
      update();
      return result['code'] == 200;
    } catch (e) {
      // Even if the API call fails, clear the local session
      _clearSession();
      print("userLogout error: $e");
      return false;
    } finally {
      logoutLoading(false);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // ME  — GET api/v1/auth/me
  // ─────────────────────────────────────────────────────────────
  /// Refreshes the user profile from the server.
  /// Useful after profile edits or on app resume.
  Future<bool> fetchMe() async {
    try {
      meLoading(true);
      final result = await AuthServices.instance.getMeFromApi(token.value);

      if (result['code'] == 200) {
        final data = result['data'];
        // /me returns { status, message, data: { user fields } }
        // Wrap it so AuthModel.fromJson can parse it the same way
        final wrapped = {
          'status':  data['status'],
          'message': data['message'],
          'data': {
            'token':      token.value,      // keep existing token
            'expires_at': expiresAt.value,  // keep existing expiry
            'user':       data['data'],     // user is directly under data.data
          },
        };
        authModel.value = AuthModel.fromJson(wrapped);
        box.write("auth_model", wrapped);
        update();
        return true;
      }
      return false;
    } catch (e) {
      print("fetchMe error: $e");
      return false;
    } finally {
      meLoading(false);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // REFRESH TOKEN  — POST api/v1/auth/refresh
  // ─────────────────────────────────────────────────────────────
  /// Silently rotates the token before it expires.
  /// Call this from a background timer or on app foreground.
  Future<bool> refreshToken() async {
    try {
      if (token.value.isEmpty) return false;

      final result =
      await AuthServices.instance.refreshTokenFromApi(token.value);

      if (result['code'] == 200) {
        final data     = result['data'];          // { status, message, data: { token, expires_at } }
        final newToken = data['data']?['token']      as String?;
        final newExpiry= data['data']?['expires_at'] as String?;

        if (newToken != null) {
          token.value     = newToken;
          expiresAt.value = newExpiry ?? '';

          box.write("token",      newToken);
          box.write("expires_at", newExpiry);

          // Update auth_model in storage with new token
          final stored = box.read("auth_model");
          if (stored != null) {
            stored['data']?['token']      = newToken;
            stored['data']?['expires_at'] = newExpiry;
            box.write("auth_model", stored);
          }
          update();
          return true;
        }
      }
      return false;
    } catch (e) {
      print("refreshToken error: $e");
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────
  // CHECK TOKEN  (called on app start / after login)
  // ─────────────────────────────────────────────────────────────
  void checkToken() {
    final _token     = box.read("token");
    final _id        = box.read("id");
    final _model     = box.read("auth_model");
    final _expiresAt = box.read("expires_at");

    if (_token != null && _id != null) {
      token.value     = _token.toString();
      userId.value    = _id.toString();
      expiresAt.value = _expiresAt?.toString() ?? '';
      if (_model != null) {
        authModel.value = AuthModel.fromJson(_model);
      }
      isUserExists(true);
    } else {
      isUserExists(false);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────

  /// Returns true if the stored token has already expired locally.
  bool get isTokenExpired {
    if (expiresAt.value.isEmpty) return false;
    try {
      final expiry = DateTime.parse(expiresAt.value);
      return DateTime.now().isAfter(expiry);
    } catch (_) {
      return false;
    }
  }

  /// Clears all session data from storage and resets observables.
  void _clearSession() {
    box.remove("token");
    box.remove("id");
    box.remove("expires_at");
    box.remove("auth_model");

    token.value       = '';
    userId.value      = '';
    expiresAt.value   = '';
    authModel.value   = AuthModel();
    isUserExists(false);
  }
}
