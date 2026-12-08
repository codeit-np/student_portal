import 'package:codeit/controller/connectivity_controller.dart';
import 'package:codeit/utils/app_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class NoInternetPage extends StatefulWidget {
  const NoInternetPage({super.key});

  @override
  State<NoInternetPage> createState() => _NoInternetPageState();
}

class _NoInternetPageState extends State<NoInternetPage> {
  final ConnectivityController controller = ConnectivityController.to;
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    _worker = ever(controller.isConnected, (bool connected) {
      if (connected && mounted && (Get.key.currentState?.canPop() ?? false)) {
        Future.microtask(() {
          if (mounted) Get.back();
        });
      }
    });
  }

  @override
  void dispose() {
    _worker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColor.backgroundColor,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColor.errorRed.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 64,
                    color: AppColor.errorRed,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'No Internet Connection',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColor.darkNavy,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Please check your Wi-Fi or mobile data connection. This screen will close automatically once you are back online.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColor.subtitleColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
