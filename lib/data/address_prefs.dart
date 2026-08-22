import 'package:shared_preferences/shared_preferences.dart';

class AddressPrefs {
  static const _keyIPAddress = 'ip_address';

  /// Save IP address
  static Future<void> setIPAddress(String ip) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyIPAddress, ip);
  }

  /// Get saved IP address
  static Future<String?> getIPAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyIPAddress);
  }

  /// Optional: clear IP
  static Future<void> clearIPAddress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIPAddress);
  }
}
