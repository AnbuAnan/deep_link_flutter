import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginPage extends StatelessWidget {
  final _email = TextEditingController();

  LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DeepLink MVP - Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('This is a demo app that opens via deep links.'),
            const SizedBox(height: 12),
            TextField(controller: _email, decoration: InputDecoration(labelText: 'Email (demo)')),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                // In a real app you'd call backend to send a magic link.
                Get.snackbar('Demo', 'Send your deep link manually (see README).');
              },
              child: const Text('Send Magic Link (demo)'),
            ),
            const SizedBox(height: 24),
            const Text('Try opening these links (on device):'),
            const SizedBox(height: 8),
            SelectableText('Custom scheme example:\nmyapp://magic?msg=hello_from_custom', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            SelectableText('HTTPS example:\nhttps://example.com/magic?msg=hello_from_https', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
