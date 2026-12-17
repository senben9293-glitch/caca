import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'sms_service.dart';

class TelegramService {
  static bool _running = false;
  static String _token = '';
  static String _chatId = '';
  static int _offset = 0;
  static Timer? _timer;

  static void start(String token, String chatId) {
    _token = token;
    _chatId = chatId;
    _running = true;
    _offset = 0;
    _poll();
  }

  static void stop() {
    _running = false;
    _timer?.cancel();
  }

  static void _poll() {
    if (!_running) return;
    _timer = Timer(const Duration(seconds: 2), () async {
      await _fetchUpdates();
      _poll();
    });
  }

  static Future<void> _fetchUpdates() async {
    try {
      final url = Uri.parse(
        'https://api.telegram.org/bot$_token/getUpdates'
        '?offset=$_offset&timeout=10',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);
      if (data['ok'] != true) return;

      for (final update in data['result']) {
        _offset = update['update_id'] + 1;
        final message = update['message'];
        if (message == null) continue;

        final fromId = message['chat']?['id']?.toString() ?? '';
        if (fromId != _chatId) continue;

        final text = message['text']?.toString() ?? '';
        await _handleCommand(text);
      }
    } catch (_) {
      // sessizce devam et
    }
  }

  static Future<void> _handleCommand(String text) async {
    if (!text.startsWith('/sms ')) return;
    final parts = text.substring(5).trim().split(' ');
    if (parts.length < 2) {
      await _reply('Kullanim: /sms 138xxxx mesaj');
      return;
    }
    final phone = parts.first;
    final message = parts.sublist(1).join(' ');
    final ok = await SmsService.send(phone, message);
    await _reply(ok ? 'SMS gonderildi: $phone' : 'SMS gonderilemedi');
  }

  static Future<void> _reply(String text) async {
    try {
      final url = Uri.parse('https://api.telegram.org/bot$_token/sendMessage');
      await http.post(url, body: {
        'chat_id': _chatId,
        'text': text,
      });
    } catch (_) {}
  }
}