import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'telegram_service.dart';
import 'sms_service.dart';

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
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _storage = const FlutterSecureStorage();
  final _tokenController = TextEditingController();
  final _chatIdController = TextEditingController();
  bool _running = false;
  String _status = 'Durduruldu';

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final token = await _storage.read(key: 'bot_token') ?? '';
    final chatId = await _storage.read(key: 'chat_id') ?? '';
    _tokenController.text = token;
    _chatIdController.text = chatId;
  }

  Future<void> _saveAndStart() async {
    final token = _tokenController.text.trim();
    final chatId = _chatIdController.text.trim();
    if (token.isEmpty || chatId.isEmpty) {
      setState(() => _status = 'Token ve Chat ID gerekli');
      return;
    }
    await _storage.write(key: 'bot_token', value: token);
    await _storage.write(key: 'chat_id', value: chatId);

    final granted = await SmsService.requestPermission();
    if (!granted) {
      setState(() => _status = 'SMS izni reddedildi');
      return;
    }

    TelegramService.start(token, chatId);
    setState(() {
      _running = true;
      _status = 'Calisiyor - Telegram dinleniyor';
    });
  }

  void _stop() {
    TelegramService.stop();
    setState(() {
      _running = false;
      _status = 'Durduruldu';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Telegram SMS Bot')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _tokenController,
              decoration: const InputDecoration(
                labelText: 'Bot Token',
                hintText: 'BotFather\'dan alin',
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _chatIdController,
              decoration: const InputDecoration(
                labelText: 'Chat ID',
                hintText: 'Sadece bu kullanicidan komut kabul edilir',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _running ? null : _saveAndStart,
              child: const Text('Kaydet ve Baslat'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _running ? _stop : null,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Durdur'),
            ),
            const SizedBox(height: 20),
            Text(_status, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            const Text(
              'Kullanim: Botunuza "/sms 138xxxx mesaj" yazin',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}