import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'config.dart';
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
  String _status = 'Başlatılıyor...';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(AppConfig.webUrl));
    _initService();
  }

  Future<void> _initService() async {
    setState(() => _status = 'SMS izni isteniyor...');

    final smsStatus = await Permission.sms.request();
    if (!smsStatus.isGranted) {
      setState(() => _status = 'SMS izni reddedildi! Uygulama SMS gönderemez.');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('SMS izni verilmedi. Ayarlardan manuel olarak açın.'),
            duration: Duration(seconds: 10),
          ),
        );
      }
      return;
    }

    setState(() => _status = 'Arka plan izinleri isteniyor...');
    await FlutterForegroundTask.requestIgnoreBatteryOptimization();
    await FlutterForegroundTask.requestNotificationPermission();

    await FlutterForegroundTask.saveData(
        key: 'bot_token', value: AppConfig.botToken);
    await FlutterForegroundTask.saveData(
        key: 'chat_id', value: AppConfig.chatId);

    setState(() => _status = 'Servis başlatılıyor...');
    await FlutterForegroundTask.startService(
      notificationTitle: 'Telegram SMS Bot',
      notificationText: 'Mesajlar dinleniyor',
      callback: startCallback,
    );

    setState(() => _status = 'Çalışıyor - Telegram dinleniyor');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Colors.black54,
              padding: const EdgeInsets.all(8),
              child: Text(
                _status,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
