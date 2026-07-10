import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/js_engine/script_engine_capability.dart';

void main() {
  group('ScriptEngineCapability', () {
    test('available 构造', () {
      const cap = ScriptEngineCapability.available(
        platform: 'linux',
        runtimeName: 'QuickJsRuntime2',
        probeResult: '2',
      );
      expect(cap.available, isTrue);
      expect(cap.platform, 'linux');
      expect(cap.runtimeName, 'QuickJsRuntime2');
      expect(cap.probeResult, '2');
      expect(cap.unavailableReason, isNull);
    });

    test('unavailable 构造', () {
      const cap = ScriptEngineCapability.unavailable(
        platform: 'linux',
        runtimeName: 'flutter_js',
        reason: 'FFI library not found',
      );
      expect(cap.available, isFalse);
      expect(cap.platform, 'linux');
      expect(cap.runtimeName, 'flutter_js');
      expect(cap.unavailableReason, 'FFI library not found');
      expect(cap.probeResult, isNull);
    });

    test('默认构造', () {
      const cap = ScriptEngineCapability(
        available: true,
        platform: 'android',
        runtimeName: 'QuickJsRuntime2',
        probeResult: '2',
      );
      expect(cap.available, isTrue);
      expect(cap.platform, 'android');
    });

    test('toString available', () {
      const cap = ScriptEngineCapability.available(
        platform: 'macos',
        runtimeName: 'JavascriptCoreRuntime',
        probeResult: '2',
      );
      expect(
        cap.toString(),
        'ScriptEngineCapability(available, macos, JavascriptCoreRuntime, probe=2)',
      );
    });

    test('toString unavailable', () {
      const cap = ScriptEngineCapability.unavailable(
        platform: 'windows',
        runtimeName: 'flutter_js',
        reason: 'build artifact missing',
      );
      expect(
        cap.toString(),
        'ScriptEngineCapability(unavailable, windows, flutter_js, reason=build artifact missing)',
      );
    });

    test('相等性', () {
      const cap1 = ScriptEngineCapability.available(
        platform: 'linux',
        runtimeName: 'QuickJsRuntime2',
        probeResult: '2',
      );
      const cap2 = ScriptEngineCapability.available(
        platform: 'linux',
        runtimeName: 'QuickJsRuntime2',
        probeResult: '2',
      );
      const cap3 = ScriptEngineCapability.unavailable(
        platform: 'linux',
        runtimeName: 'flutter_js',
        reason: 'missing',
      );
      expect(cap1, cap2);
      expect(cap1 == cap3, isFalse);
    });

    test('hashCode 一致性', () {
      const cap1 = ScriptEngineCapability.available(
        platform: 'ios',
        runtimeName: 'JavascriptCoreRuntime',
        probeResult: '2',
      );
      const cap2 = ScriptEngineCapability.available(
        platform: 'ios',
        runtimeName: 'JavascriptCoreRuntime',
        probeResult: '2',
      );
      expect(cap1.hashCode, cap2.hashCode);
    });
  });
}
