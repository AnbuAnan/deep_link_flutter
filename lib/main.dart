import 'package:deep_link_mvp/controller/auth_controller.dart';
import 'package:deep_link_mvp/page/home_page.dart';
import 'package:deep_link_mvp/page/login_page.dart';
import 'package:deep_link_mvp/service/deeplink_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register controller(s)
  Get.put(AuthController());

  // Initialize deeplink listener (captures cold start and stream)
  await DeeplinkService.init();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'DeepLink MVP',
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => LoginPage()),
        GetPage(name: '/home', page: () => HomePage()),
      ],
    );
  }
}
