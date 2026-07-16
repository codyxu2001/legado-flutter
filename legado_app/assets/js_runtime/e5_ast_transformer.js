(function () {
  'use strict';
  const functionTypes = new Set(['FunctionDeclaration', 'FunctionExpression', 'ArrowFunctionExpression']);
  function unsupported(message, node) {
    const location = node && node.loc ? ` at ${node.loc.start.line}:${node.loc.start.column}` : '';
    const error = new Error(`unsupportedSyntax: ${message}${location}`);
    error.code = 'unsupportedSyntax';
    throw error;
  }
  function children(node) {
    const result = [];
    for (const key of Object.keys(node)) {
      if (key === 'loc' || key === 'start' || key === 'end') continue;
      const value = node[key];
      if (Array.isArray(value)) {
        for (let index = 0; index < value.length; index += 1) {
          if (value[index] && typeof value[index].type === 'string') result.push({node: value[index], parent: node, key, index});
        }
      } else if (value && typeof value.type === 'string') {
        result.push({node: value, parent: node, key, index: null});
      }
    }
    return result;
  }
  function walk(root, visitor, ancestors = []) {
    visitor(root, ancestors);
    const next = ancestors.concat(root);
    for (const child of children(root)) walk(child.node, visitor, next);
  }
  function replace(parent, key, index, value) {
    if (index === null) parent[key] = value;
    else parent[key][index] = value;
  }
  function memberName(node) {
    if (!node || node.type !== 'MemberExpression') return null;
    if (!node.computed && node.property.type === 'Identifier') return node.property.name;
    if (node.computed && node.property.type === 'Literal' && typeof node.property.value === 'string') return node.property.value;
    return null;
  }
  function hostMethod(node, methods) {
    if (!node || node.type !== 'MemberExpression' || node.object.type !== 'Identifier' || node.object.name !== 'java') return null;
    const name = memberName(node);
    return name && methods.has(name) ? name : null;
  }
  function enclosingFunction(ancestors) {
    for (let index = ancestors.length - 1; index >= 0; index -= 1) {
      if (functionTypes.has(ancestors[index].type)) return ancestors[index];
    }
    return null;
  }
  function isPromiseChain(call, parent, grandparent) {
    if (!parent || parent.type !== 'MemberExpression' || parent.object !== call) return false;
    const name = memberName(parent);
    return (name === 'then' || name === 'catch' || name === 'finally') && grandparent && grandparent.type === 'CallExpression' && grandparent.callee === parent;
  }
  function transform(source, methodNames) {
    const methods = new Set(methodNames);
    let ast;
    try {
      ast = acorn.parse(source, {ecmaVersion: 'latest', sourceType: 'script', allowAwaitOutsideFunction: true, locations: true});
    } catch (error) {
      unsupported(`JavaScript parse failed: ${error.message}`);
    }
    const aliases = new Map();
    const aliasBindings = new Set();
    const functions = new Map();
    walk(ast, (node, ancestors) => {
      let id = null;
      let init = null;
      if (node.type === 'VariableDeclarator') { id = node.id; init = node.init; }
      else if (node.type === 'AssignmentExpression' && node.operator === '=') { id = node.left; init = node.right; }
      if (id && id.type === 'Identifier') {
        const method = hostMethod(init, methods);
        if (method) {
          aliases.set(id.name, method);
          aliasBindings.add(id);
        }
        if (init && functionTypes.has(init.type)) functions.set(id.name, init);
      }
      if (node.type === 'FunctionDeclaration' && node.id) functions.set(node.id.name, node);
      if (id && id.type !== 'Identifier' && hostMethod(init, methods)) unsupported('destructured E5 method aliases are not supported', node);
      if (node.type === 'Identifier' && node.name === 'java') {
        const declaration = ancestors[ancestors.length - 1];
        if ((declaration && declaration.type === 'VariableDeclarator' && declaration.id === node) ||
            (declaration && functionTypes.has(declaration.type) && declaration.params.includes(node))) {
          unsupported('shadowing the java host object is not supported', node);
        }
      }
    });
    function bindingIdentifiers(pattern, result = []) {
      if (!pattern) return result;
      if (pattern.type === 'Identifier') result.push(pattern);
      else if (pattern.type === 'RestElement') bindingIdentifiers(pattern.argument, result);
      else if (pattern.type === 'AssignmentPattern') bindingIdentifiers(pattern.left, result);
      else if (pattern.type === 'ArrayPattern') for (const item of pattern.elements) bindingIdentifiers(item, result);
      else if (pattern.type === 'ObjectPattern') for (const property of pattern.properties) bindingIdentifiers(property.value || property.argument, result);
      return result;
    }
    walk(ast, (node) => {
      const bindings = [];
      if (node.type === 'VariableDeclarator') bindingIdentifiers(node.id, bindings);
      else if (functionTypes.has(node.type)) {
        if (node.id) bindings.push(node.id);
        for (const parameter of node.params) bindingIdentifiers(parameter, bindings);
      } else if (node.type === 'ClassDeclaration' && node.id) bindings.push(node.id);
      else if (node.type === 'CatchClause') bindingIdentifiers(node.param, bindings);
      for (const binding of bindings) {
        if (aliases.has(binding.name) && !aliasBindings.has(binding)) {
          unsupported(`E5 alias ${binding.name} is shadowed by another binding`, binding);
        }
      }
      if (node.type === 'AssignmentExpression' && node.left.type === 'Identifier' && aliases.has(node.left.name) && !hostMethod(node.right, methods)) {
        unsupported(`E5 alias ${node.left.name} is reassigned`, node);
      }
      if (node.type === 'UpdateExpression' && node.argument.type === 'Identifier' && aliases.has(node.argument.name)) {
        unsupported(`E5 alias ${node.argument.name} is reassigned`, node);
      }
    });
    const asyncFunctions = new Set();
    const wrappedCalls = new Set();
    function callMethod(call) {
      if (!call || call.type !== 'CallExpression') return null;
      return hostMethod(call.callee, methods) || (call.callee.type === 'Identifier' ? aliases.get(call.callee.name) : null);
    }
    function wrapAwait(call, parent, key, index, ancestors) {
      if (wrappedCalls.has(call) || (parent && parent.type === 'AwaitExpression')) return;
      const fn = enclosingFunction(ancestors);
      if (fn) asyncFunctions.add(fn);
      replace(parent, key, index, {type: 'AwaitExpression', argument: call});
      wrappedCalls.add(call);
    }
    function transformCalls(predicate) {
      function visit(node, parent, key, index, ancestors) {
        const snapshot = children(node);
        const next = ancestors.concat(node);
        for (const child of snapshot) visit(child.node, child.parent, child.key, child.index, next);
        if (node.type !== 'CallExpression' || !predicate(node)) return;
        const grandparent = ancestors[ancestors.length - 2];
        if (!isPromiseChain(node, parent, grandparent)) wrapAwait(node, parent, key, index, ancestors);
      }
      for (const child of children(ast)) visit(child.node, child.parent, child.key, child.index, [ast]);
    }
    transformCalls(call => callMethod(call) !== null);
    let changed = true;
    while (changed) {
      const before = wrappedCalls.size;
      const asyncNames = new Set();
      for (const [name, fn] of functions) if (asyncFunctions.has(fn)) asyncNames.add(name);
      transformCalls(call => call.callee.type === 'Identifier' && asyncNames.has(call.callee.name));
      changed = wrappedCalls.size !== before;
    }
    for (const fn of asyncFunctions) fn.async = true;
    const mapCalls = new Set();
    walk(ast, (node, ancestors) => {
      if (!functionTypes.has(node.type) || !asyncFunctions.has(node)) return;
      const container = ancestors[ancestors.length - 1];
      if (!container || container.type !== 'CallExpression' || !container.arguments.includes(node)) return;
      const method = memberName(container.callee);
      if (method === 'then' || method === 'catch' || method === 'finally') return;
      if (method !== 'map') unsupported(`async E5 callback passed to ${method || 'unknown call'}`, container);
      mapCalls.add(container);
    });
    for (const mapCall of mapCalls) {
      let location = null;
      walk(ast, node => {
        if (location) return;
        for (const child of children(node)) if (child.node === mapCall) location = child;
      });
      if (!location) unsupported('unable to preserve async map result', mapCall);
      const allCall = {type: 'CallExpression', optional: false, callee: {type: 'MemberExpression', computed: false, optional: false, object: {type: 'Identifier', name: 'Promise'}, property: {type: 'Identifier', name: 'all'}}, arguments: [mapCall]};
      replace(location.parent, location.key, location.index, {type: 'AwaitExpression', argument: allCall});
    }
    walk(ast, (node, ancestors) => {
      const method = hostMethod(node, methods);
      if (!method) return;
      const parent = ancestors[ancestors.length - 1];
      const isCallee = parent && parent.type === 'CallExpression' && parent.callee === node;
      const isAlias = parent && ((parent.type === 'VariableDeclarator' && parent.init === node) || (parent.type === 'AssignmentExpression' && parent.right === node));
      if (!isCallee && !isAlias) unsupported(`E5 method reference java.${method} escapes static analysis`, node);
    });
    let hasTopLevelAwait = false;
    walk(ast, (node, ancestors) => {
      if (node.type === 'AwaitExpression' && !enclosingFunction(ancestors)) hasTopLevelAwait = true;
    });
    if (wrappedCalls.size === 0 && !hasTopLevelAwait) return source;
    function preserveCompletion(statement) {
      if (!statement) return statement;
      if (statement.type === 'ExpressionStatement') {
        return {type: 'ReturnStatement', argument: statement.expression};
      }
      if (statement.type === 'BlockStatement' && statement.body.length) {
        const last = statement.body.length - 1;
        statement.body[last] = preserveCompletion(statement.body[last]);
      } else if (statement.type === 'IfStatement') {
        statement.consequent = preserveCompletion(statement.consequent);
        if (statement.alternate) statement.alternate = preserveCompletion(statement.alternate);
      } else if (statement.type === 'TryStatement') {
        statement.block = preserveCompletion(statement.block);
        if (statement.handler) statement.handler.body = preserveCompletion(statement.handler.body);
      }
      return statement;
    }
    const body = ast.body;
    if (body.length) body[body.length - 1] = preserveCompletion(body[body.length - 1]);
    const wrapper = {type: 'CallExpression', optional: false, callee: {type: 'ArrowFunctionExpression', id: null, expression: false, generator: false, async: true, params: [], body: {type: 'BlockStatement', body}}, arguments: []};
    return astring.generate(wrapper);
  }
  globalThis.__legadoTransformE5 = function (source, methods) {
    try { return JSON.stringify({ok: true, code: transform(source, methods)}); }
    catch (error) { return JSON.stringify({ok: false, code: error && error.code ? error.code : 'unsupportedSyntax', error: error && error.message ? error.message : String(error)}); }
  };
})();
