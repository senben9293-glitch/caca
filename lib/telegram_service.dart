import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'sms_service.dart';

@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(TelegramTaskHandler());
}

class TelegramTaskHandler extends TaskHandler {
  String _token = '';
  String _chatId = '';
  int _offset = 0;
  Timer? _timer;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _token = await FlutterForegroundTask.getData<String>(key: 'bot_token') ?? '';
    _chatId = await FlutterForegroundTask.getData<String>(key: 'chat_id') ?? '';
    _poll();
  }

  void _poll() {
    _timer = Timer(const Duration(seconds: 2), () async {
      await _fetchUpdates();
      _poll();
    });
  }

  Future<void> _fetchUpdates() async {
    if (_token.isEmpty || _chatId.isEmpty) return;
    try {
      final url = Uri.parse(
        'https://api.telegram.org/bot$_token/getUpdates?offset=$_offset&timeout=10',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);
      if (data['ok'] != true) return;

      for (final update in data['result']) {
        _offset = update['update_id'] + 1;
        final message = update['message'];
        if (message == null) continue;
        if (message['chat']?['id']?.toString() != _chatId) continue;

        final text = message['text']?.toString() ?? '';
        await _handleCommand(text);
      }
    } catch (_) {}
  }

  Future<void> _handleCommand(String text) async {
    if (!text.startsWith('/sms ')) return;
    final parts = text.substring(5).trim().split(' ');
    if (parts.length < 2) return;
    final phone = parts.first;
    final message = parts.sublist(1).join(' ');
    final ok = await SmsService.send(phone, message);
    await _reply(ok ? 'SMS gonderildi: $phone' : 'SMS gonderilemedi');
  }

  Future<void> _reply(String text) async {
    try {
      final url = Uri.parse('https://api.telegram.org/bot$_token/sendMessage');
      await http.post(url, body: {'chat_id': _chatId, 'text': text});
    } catch (_) {}
  }

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    _timer?.cancel();
  }
}
