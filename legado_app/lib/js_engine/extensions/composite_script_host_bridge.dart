import '../script_engine.dart';

/// Combines independently scoped extension groups into one per-eval bridge.
class CompositeScriptHostBridge implements ScriptHostBridge {
  CompositeScriptHostBridge(Iterable<ScriptHostBridge> bridges)
    : _bridges = List<ScriptHostBridge>.unmodifiable(bridges) {
    for (final bridge in _bridges) {
      for (final method in bridge.methodNames) {
        if (_owners.containsKey(method)) {
          throw ArgumentError('Duplicate JS host method: $method');
        }
        _owners[method] = bridge;
      }
    }
  }

  final List<ScriptHostBridge> _bridges;
  final Map<String, ScriptHostBridge> _owners = {};

  @override
  Set<String> get methodNames => Set<String>.unmodifiable(_owners.keys);

  @override
  Set<String> get asyncMethodNames => Set<String>.unmodifiable(
    _bridges.expand((bridge) => bridge.asyncMethodNames),
  );

  ScriptHostBridge _owner(String method) {
    final owner = _owners[method];
    if (owner == null) throw StateError('Unregistered JS host method: $method');
    return owner;
  }

  @override
  Object? invokeForJs(String method, List<Object?> args) =>
      _owner(method).invokeForJs(method, args);

  @override
  Future<Object?> invokeForJsAsync(String method, List<Object?> args) =>
      _owner(method).invokeForJsAsync(method, args);

  @override
  void cancelAsyncInvocations(String reason) {
    for (final bridge in _bridges) {
      bridge.cancelAsyncInvocations(reason);
    }
  }
}
