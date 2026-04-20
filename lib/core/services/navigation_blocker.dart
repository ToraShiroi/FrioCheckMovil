import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class NavigationBlocker {
  static const _channel = MethodChannel('com.FrioCheck.app/nav_blocker');

  /// Activa o desactiva el bloqueo de hardware para el botón de retroceso.
  static Future<void> setBackBlocked(bool blocked) async {
    try {
      await _channel.invokeMethod('setBackBlocked', blocked);
      debugPrint('DEBUG NAV: Native block state set to: $blocked');
    } on PlatformException catch (e) {
      debugPrint('DEBUG NAV: Error setting native block: ${e.message}');
    }
  }

  /// Autoriza el cierre físico de la App (necesario para el Escudo de Titanio).
  static Future<void> allowExit() async {
    try {
      await _channel.invokeMethod('allowExit');
      debugPrint('DEBUG NAV: Native exit ALLOWED');
    } on PlatformException catch (e) {
      debugPrint('DEBUG NAV: Error allowing native exit: ${e.message}');
    }
  }

  /// Escucha intentos de retroceso nativo desde el hardware.
  static void setupNativeListener(VoidCallback onBackAttempt) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onNativeBackAttempt') {
        debugPrint('DEBUG NAV: Native back attempt intercepted!');
        onBackAttempt();
      }
    });
  }
}
