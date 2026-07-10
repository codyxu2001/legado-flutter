// js_engine 模块 barrel export。
//
// 只导出抽象、factory、capability、公开模型。
// 不导出 platform impl（impl/flutter_js_script_engine.dart、impl/mock_script_engine.dart）；
// 调用方通过 ScriptEngineFactory.create() 获取具体 ScriptEngine 实例，
// 测试如需直接验证 impl，请在测试文件中显式 import 具体 impl 路径。
export 'script_engine.dart';
export 'script_engine_capability.dart';
export 'script_engine_factory.dart';
