import 'package:get/get.dart';

class AuthController extends GetxController {
  var lastDeepLinkMessage = ''.obs;

  void handleIncomingDeepLink(String message) {
    lastDeepLinkMessage.value = message;
    // For MVP: navigate to home and show message
    Get.offAllNamed('/home', arguments: {'msg': message});
  }
}
