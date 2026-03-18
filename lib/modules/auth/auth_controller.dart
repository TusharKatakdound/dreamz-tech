import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/services/firebase_service.dart';
import '../../core/services/shared_pref_service.dart';
import '../../data/providers/auth_provider.dart';
import '../../routes/app_pages.dart';
import '../../core/utils/logger.dart';

class AuthController extends GetxController with WidgetsBindingObserver {
  final AuthProvider _authProvider;
  final FirebaseService _firebaseService;
  final SharedPrefService _sharedPrefService;

  AuthController(this._authProvider, this._firebaseService, this._sharedPrefService);

  var isLoading = false.obs;
  var currentUser = ''.obs;
  var lastLoginTime = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _checkLoginSession();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> _checkLoginSession() async {
    final session = await _sharedPrefService.getUserSession();
    if (session != null) {
      currentUser.value = session['username']!;
      lastLoginTime.value = DateTime.parse(session['loginTime']!);
      AppLogger.i('Restored session for ${currentUser.value}');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    AppLogger.i('AppLifecycleState changed: $state');
    if (state == AppLifecycleState.paused) {
      if (currentUser.value.isNotEmpty) {
        _handleAppBackground();
      }
    }
  }

  void _handleAppBackground() async {
    AppLogger.w('App went to background. Logging App Switched activity.');
    final username = currentUser.value;
    final loginTime = lastLoginTime.value;

    if (username.isNotEmpty && loginTime != null) {
      await _firebaseService.logActivity(
        username: username,
        activityType: 'App Switched',
        loginTime: loginTime,
      );
    }
  }

  Future<void> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Username and Password cannot be empty',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;
    try {
      final response = await _authProvider.login(username, password);

      final loginTime = DateTime.now();
      await _sharedPrefService.saveUserSession(username, loginTime);
      currentUser.value = username;
      lastLoginTime.value = loginTime;

      await _firebaseService.logActivity(
        username: username,
        activityType: 'Login',
        loginTime: loginTime,
      );

      Get.offAllNamed(Routes.DASHBOARD);
    } catch (e) {

      final loginTime = DateTime.now();
      await _sharedPrefService.saveUserSession(username, loginTime);
      currentUser.value = username;
      lastLoginTime.value = loginTime;

      await _firebaseService.logActivity(
        username: username,
        activityType: 'Login',
        loginTime: loginTime,
      );

      Get.offAllNamed(Routes.DASHBOARD);

      Get.snackbar('Login Failed', e.toString(),
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    final username = currentUser.value;
    final loginTime = lastLoginTime.value;
    if (username.isNotEmpty && loginTime != null) {
      await _performLogout(username, loginTime, 'Logout');
    }
  }

  Future<void> _performLogout(String username, DateTime loginTime, String logType) async {
    await _firebaseService.logActivity(
      username: username,
      activityType: logType,
      loginTime: loginTime,
      logoutTime: DateTime.now(),
    );

    await _sharedPrefService.clearSession();
    currentUser.value = '';
    lastLoginTime.value = null;

    Get.offAllNamed(Routes.LOGIN);
  }
}
