import 'package:flutter_send_sms/flutter_send_sms.dart';
import 'package:permission_handler/permission_handler.dart';

class SmsService {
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
      await FlutterSendSms.sendSms(phone, message);
      print('SMS sent: $phone');
      return true;
    } catch (e) {
      print('SMS send error: $e');
      return false;
    }
  }
}
