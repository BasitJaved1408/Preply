import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future> checkAllPermissions() async {
    final notification = await Permission.notification.isGranted;
    final exactAlarm = await Permission.scheduleExactAlarm.isGranted;
    final battery = await Permission.ignoreBatteryOptimizations.isGranted;
    final overlay = await Permission.systemAlertWindow.isGranted;

    return <String, bool>{
      'notifications': notification,
      'exactAlarm': exactAlarm,
      'battery': battery,
      'overlay': overlay,
    };
  }

  static Future<void> requestNotifications() async {
    await Permission.notification.request();
  }

  static Future<void> requestExactAlarm() async {
    await Permission.scheduleExactAlarm.request();
  }

  static Future<void> requestBatteryOptimization() async {
    await Permission.ignoreBatteryOptimizations.request();
  }

  static Future<void> requestOverlayPermission() async {
    await Permission.systemAlertWindow.request();
  }

  static Future<void> requestAllSequentially() async {
    await requestNotifications();
    await requestExactAlarm();
    await requestBatteryOptimization();
    await requestOverlayPermission();
  }
}
