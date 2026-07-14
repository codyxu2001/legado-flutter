import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:legado_app/js_engine/js_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final suffix =
      '${Platform.operatingSystem}_${DateTime.now().microsecondsSinceEpoch}';

  testWidgets('platform smoke: SharedPreferences round trip', (_) async {
    final preferences = await SharedPreferences.getInstance();
    final key = 'legado_smoke_preferences_$suffix';
    try {
      expect(await preferences.setString(key, 'ready'), isTrue);
      expect(preferences.getString(key), 'ready');
    } finally {
      await preferences.remove(key);
    }
  });

  testWidgets('platform smoke: SecureStorage round trip', (_) async {
    const storage = FlutterSecureStorage();
    final key = 'legado_smoke_secure_$suffix';
    try {
      await storage.write(key: key, value: 'ready');
      expect(await storage.read(key: key), 'ready');
    } finally {
      await storage.delete(key: key);
    }
  });

  testWidgets('platform smoke: production QuickJS runtime', (_) async {
    final engine = const ScriptEngineFactory().create(
      mode: ScriptEngineMode.auto,
    );
    try {
      final result = await engine.eval('6 * 7');
      expect(result.isSuccess, isTrue, reason: result.error?.message);
      expect(result.value, 42);
    } finally {
      await engine.dispose();
    }
  });
}
