import 'package:deep_link_mvp/controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final msg = args['msg'] as String? ?? '';
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Home (DeepLink MVP)')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('App opened via deep link!', style: TextStyle(fontSize: 18)),
            SizedBox(height: 12),
            Text('Message: ${msg.isEmpty ? auth.lastDeepLinkMessage.value : msg}', textAlign: TextAlign.center),
            SizedBox(height: 20),
            ElevatedButton(onPressed: () {
              Get.offAllNamed('/login');
            }, child: Text('Back to Login')),
          ],
        ),
      ),
    );
  }
}
