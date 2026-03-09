import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:deep_link_mvp/controller/auth_controller.dart';

class DeeplinkService {
  // MethodChannel name used by native code
  static const MethodChannel _channel = MethodChannel('deeplink_channel');

  // optional stream for other parts of app (if you want)
  static final StreamController<Uri> _uriStreamController =
      StreamController.broadcast();
  static Stream<Uri> get uriStream => _uriStreamController.stream;

  // init: call this BEFORE runApp or right after WidgetsBinding.ensureInitialized()
  static Future<void> init() async {
    // 1) Listen for native -> Dart calls (native will call invokeMethod("onLink", url))
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'onLink') {
        final dynamic args = call.arguments;
        if (args is String && args.isNotEmpty) {
          try {
            final uri = Uri.parse(args);
            _handleUri(uri);
          } catch (e) {
            // ignore bad uri
            debugPrint('onLink parse error: $e');
          }
        }
      }
      return null;
    });

    // 2) Ask native for the initial link (cold start)
    try {
      final initial = await _channel.invokeMethod<String>('getInitialLink');
      if (initial != null && initial.isNotEmpty) {
        try {
          final uri = Uri.parse(initial);
          _handleUri(uri);
        } catch (e) {
          debugPrint('getInitialLink parse error: $e');
        }
      }
    } on PlatformException catch (e) {
      debugPrint('getInitialLink failed: ${e.message}');
    } catch (e) {
      debugPrint('getInitialLink unknown error: $e');
    }
  }

  static void _handleUri(Uri uri) {
    debugPrint('Received deep link (Dart): $uri');

    // push into stream for other listeners (optional)
    _uriStreamController.add(uri);

    // match same logic as before:
    if (uri.pathSegments.isNotEmpty && uri.pathSegments.first == 'magic') {
      final msg = uri.queryParameters['msg'] ?? '';
      final auth = Get.find<AuthController>();
      auth.handleIncomingDeepLink(msg);
    } else if (uri.scheme == 'myapp' &&
        (uri.host == 'magic' || uri.host == 'example.com')) {
      // Accept either myapp://magic or myapp://example.com style if needed
      final msg = uri.queryParameters['msg'] ?? '';
      final auth = Get.find<AuthController>();
      auth.handleIncomingDeepLink(msg);
    } else {
      debugPrint('Unhandled deep link path (Dart): $uri');
    }
  }

  static void dispose() {
    _uriStreamController.close();
  }
}
