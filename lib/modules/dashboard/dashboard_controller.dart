import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/auth_controller.dart';

class DashboardController extends GetxController with WidgetsBindingObserver {
  final AuthController _authController = Get.find<AuthController>();

  String get username => _authController.currentUser.value;

  var logs = <Map<String, dynamic>>[].obs;
  var isLoadingLogs = false.obs;
  var hasError = false.obs;
  String errorMessage = "";

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    fetchLogs();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      fetchLogs();
    }
  }

  Future<void> fetchLogs() async {
    isLoadingLogs.value = true;
    hasError.value = false;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('user_activity_logs')
          .orderBy('timestamp', descending: true)
          .get();

      logs.value = snapshot.docs.map((e) => e.data()).toList();
    } catch (e) {
      hasError.value = true;
      errorMessage = e.toString();
    } finally {
      isLoadingLogs.value = false;
    }
  }

  void onLogoutClick() {
    _authController.logout();
  }
}
