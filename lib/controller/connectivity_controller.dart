import 'dart:async';

import 'package:codeit/views/no_internet_view.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityController extends GetxController {
  static ConnectivityController get to => Get.find();

  var isConnected = true.obs;
  bool _offlinePageOpen = false;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _checkInitialConnection();
    _listenToConnectivityChanges();
  }

  Future<void> _checkInitialConnection() async {
    try {
      final results = await Connectivity().checkConnectivity();
      isConnected.value = results.any((r) => r != ConnectivityResult.none);
      _handleOfflinePage();
    } catch (_) {
      isConnected.value = true;
    }
  }

  void _listenToConnectivityChanges() {
    _subscription = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      isConnected.value = results.any((r) => r != ConnectivityResult.none);
      _handleOfflinePage();
    });
  }

  void _handleOfflinePage() {
    if (!isConnected.value && !_offlinePageOpen) {
      _offlinePageOpen = true;
      Get.to(() => const NoInternetPage(), fullscreenDialog: true)?.then((_) {
        _offlinePageOpen = false;
      });
    } else if (isConnected.value && _offlinePageOpen) {
      _offlinePageOpen = false;
      if (Get.key.currentState?.canPop() ?? false) {
        Get.back();
      }
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
