import 'package:codeit/bindings/controller_bindings.dart';
import 'package:codeit/controller/connectivity_controller.dart';
import 'package:codeit/utils/app_pages.dart';
import 'package:codeit/utils/app_theme.dart';
import 'package:codeit/views/splash_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(ConnectivityController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Code IT',
        theme: AppTheme.lightTheme,
        home: const SplashView(),
        getPages: AppPages.routes,
        initialBinding: ControllerBindings(),
      ),
    );
  }
}
