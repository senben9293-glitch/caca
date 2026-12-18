import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

class SmsService {
  static const MethodChannel _channel = MethodChannel('sms_bot/native');

  static Future<bool> requestPermission() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  static Future<bool> send(String phone, String message) async {
    final granted = await Permission.sms.isGranted;
    if (!granted) {
      final requested = await Permission.sms.request();
      if (!requested.isGranted) {
        print('SMS permission denied');
        return false;
      }
    }
    try {
      final result = await _channel.invokeMethod('sendSms', {
        'phone': phone,
        'message': message,
      });
      print('SMS sent: $phone, result: $result');
      return result == true;
    } catch (e) {
      print('SMS send error: $e');
      return false;
    }
  }
}
