// Compiles a dart2wasm-generated main module from `source` which can then
// instantiatable via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string']};
  return new CompiledApp(
      await WebAssembly.compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm modules from `bytes` which is then
// instantiatable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string']};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

// DEPRECATED: Please use `compile` or `compileStreaming` to get a compiled app,
// use `instantiate` method to get an instantiated app and then call
// `invokeMain` to invoke the main function.
export async function instantiate(modulePromise, importObjectPromise) {
  var moduleOrCompiledApp = await modulePromise;
  if (!(moduleOrCompiledApp instanceof CompiledApp)) {
    moduleOrCompiledApp = new CompiledApp(moduleOrCompiledApp);
  }
  const instantiatedApp = await moduleOrCompiledApp.instantiate(await importObjectPromise);
  return instantiatedApp.instantiatedModule;
}

// DEPRECATED: Please use `compile` or `compileStreaming` to get a compiled app,
// use `instantiate` method to get an instantiated app and then call
// `invokeMain` to invoke the main function.
export const invoke = (moduleInstance, ...args) => {
  moduleInstance.exports.$invokeMain(args);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arugments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `load-ids` option is passed. Each load ID maps to one
  //   or more wasm files as specified in the emitted JSON file. It also takes a
  //   callback that should be invoked for each loaded module with 2 arugments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDynamicModule` is a JS function that takes two string names matching,
  //   in order, a wasm file produced by the dart2wasm compiler during dynamic
  //   module compilation and a corresponding js file produced by the same
  //   compilation. It also takes a callback that should be invoked with the
  //   loaded module in a format supported by `WebAssembly.compile` or
  //   `WebAssembly.compileStreaming` and the result of using the JS 'import'
  //   API on the js file path. It should return a Promise that resolves when
  //   all the modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports,
      {loadDeferredModules, loadDynamicModule, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            _1: (decoder, codeUnits) => decoder.decode(codeUnits),
      _2: () => new TextDecoder("utf-8", {fatal: true}),
      _3: () => new TextDecoder("utf-8", {fatal: false}),
      _4: (s) => +s,
      _5: x0 => new Uint8Array(x0),
      _6: (x0,x1,x2) => x0.set(x1,x2),
      _14: x0 => x0.buffer,
      _15: x0 => x0.wasmMemory,
      _16: () => globalThis.window._flutter_skwasmInstance,
      _135: (x0,x1) => x0.appendChild(x1),
      _166: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _167: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _168: (x0,x1) => new OffscreenCanvas(x0,x1),
      _169: x0 => x0.remove(),
      _170: (x0,x1) => x0.append(x1),
      _173: x0 => x0.getReader(),
      _174: (x0,x1) => x0.item(x1),
      _183: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._183(f,arguments.length,x0) }),
      _184: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      _186: (x0,x1) => x0.getModifierState(x1),
      _187: x0 => x0.preventDefault(),
      _188: x0 => x0.stopPropagation(),
      _190: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._190(f,arguments.length,x0) }),
      _191: x0 => new window.FinalizationRegistry(x0),
      _192: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      _194: (x0,x1) => x0.unregister(x1),
      _195: (x0,x1) => x0.prepend(x1),
      _196: x0 => new Intl.Locale(x0),
      _197: (x0,x1) => x0.observe(x1),
      _198: x0 => x0.disconnect(),
      _199: (x0,x1) => x0.getAttribute(x1),
      _200: (x0,x1) => x0.contains(x1),
      _201: (x0,x1) => x0.querySelector(x1),
      _202: (x0,x1) => x0.matchMedia(x1),
      _203: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._203(f,arguments.length,x0) }),
      _204: (x0,x1,x2) => x0.call(x1,x2),
      _205: x0 => x0.blur(),
      _206: x0 => x0.hasFocus(),
      _209: (x0,x1) => x0.hasAttribute(x1),
      _210: (x0,x1) => x0.getModifierState(x1),
      _211: (x0,x1) => x0.createTextNode(x1),
      _212: x0 => x0.getBoundingClientRect(),
      _214: (x0,x1) => x0.contains(x1),
      _215: (x0,x1) => x0.closest(x1),
      _653: x0 => new Uint8Array(x0),
      _656: () => globalThis.window.flutterConfiguration,
      _658: x0 => x0.assetBase,
      _664: x0 => x0.debugShowSemanticsNodes,
      _665: x0 => x0.hostElement,
      _666: x0 => x0.multiViewEnabled,
      _667: x0 => x0.nonce,
      _669: x0 => x0.fontFallbackBaseUrl,
      _679: x0 => x0.console,
      _680: x0 => x0.devicePixelRatio,
      _681: x0 => x0.document,
      _683: x0 => x0.innerHeight,
      _684: x0 => x0.innerWidth,
      _686: x0 => x0.navigator,
      _687: x0 => x0.visualViewport,
      _689: x0 => x0.parent,
      _693: (x0,x1) => x0.getComputedStyle(x1),
      _694: x0 => x0.screen,
      _700: (x0,x1) => x0.warn(x1),
      _703: x0 => globalThis.parseFloat(x0),
      _704: () => globalThis.window,
      _710: x0 => x0.maxTouchPoints,
      _711: x0 => x0.vendor,
      _713: x0 => x0.platform,
      _714: x0 => x0.userAgent,
      _716: x0 => x0.languages,
      _717: x0 => x0.documentElement,
      _718: (x0,x1) => x0.querySelector(x1),
      _721: (x0,x1) => x0.createElement(x1),
      _725: x0 => x0.activeElement,
      _728: x0 => x0.head,
      _729: x0 => x0.body,
      _734: x0 => x0.visibilityState,
      _735: () => globalThis.document,
      _736: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._736(f,arguments.length,x0) }),
      _745: x0 => x0.target,
      _747: x0 => x0.timeStamp,
      _748: x0 => x0.type,
      _757: x0 => x0.firstChild,
      _763: (x0,x1) => { x0.textContent = x1 },
      _764: x0 => x0.parentNode,
      _766: (x0,x1) => x0.removeChild(x1),
      _775: x0 => x0.clientHeight,
      _776: x0 => x0.clientWidth,
      _780: (x0,x1) => { x0.id = x1 },
      _784: x0 => x0.tagName,
      _785: x0 => x0.style,
      _787: (x0,x1) => x0.querySelectorAll(x1),
      _788: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _789: x0 => x0.tabIndex,
      _791: (x0,x1) => x0.focus(x1),
      _792: x0 => x0.scrollTop,
      _795: x0 => x0.scrollLeft,
      _796: x0 => x0.classList,
      _804: (x0,x1) => x0.attachShadow(x1),
      _807: x0 => x0.computedStyleMap(),
      _808: (x0,x1) => x0.get(x1),
      _814: (x0,x1) => x0.getPropertyValue(x1),
      _815: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      _816: x0 => x0.offsetLeft,
      _817: x0 => x0.offsetTop,
      _818: x0 => x0.offsetParent,
      _820: (x0,x1) => { x0.name = x1 },
      _821: x0 => x0.content,
      _822: (x0,x1) => { x0.content = x1 },
      _840: (x0,x1) => { x0.nonce = x1 },
      _921: (x0,x1) => x0.fetch(x1),
      _922: x0 => x0.status,
      _924: x0 => x0.body,
      _928: x0 => x0.read(),
      _929: x0 => x0.value,
      _930: x0 => x0.done,
      _938: x0 => x0.x,
      _939: x0 => x0.y,
      _942: x0 => x0.top,
      _943: x0 => x0.right,
      _944: x0 => x0.bottom,
      _945: x0 => x0.left,
      _955: x0 => x0.height,
      _956: x0 => x0.width,
      _957: x0 => x0.scale,
      _975: x0 => x0.altKey,
      _976: x0 => x0.code,
      _977: x0 => x0.ctrlKey,
      _978: x0 => x0.key,
      _979: x0 => x0.keyCode,
      _980: x0 => x0.location,
      _981: x0 => x0.metaKey,
      _982: x0 => x0.repeat,
      _983: x0 => x0.shiftKey,
      _984: x0 => x0.isComposing,
      _1012: x0 => x0.matches,
      _1016: x0 => x0.matches,
      _1020: x0 => x0.relatedTarget,
      _1022: x0 => x0.clientX,
      _1023: x0 => x0.clientY,
      _1024: x0 => x0.offsetX,
      _1025: x0 => x0.offsetY,
      _1028: x0 => x0.button,
      _1029: x0 => x0.buttons,
      _1030: x0 => x0.ctrlKey,
      _1034: x0 => x0.pointerId,
      _1035: x0 => x0.pointerType,
      _1036: x0 => x0.pressure,
      _1037: x0 => x0.tiltX,
      _1038: x0 => x0.tiltY,
      _1039: x0 => x0.getCoalescedEvents(),
      _1042: x0 => x0.deltaX,
      _1043: x0 => x0.deltaY,
      _1044: x0 => x0.wheelDeltaX,
      _1045: x0 => x0.wheelDeltaY,
      _1046: x0 => x0.deltaMode,
      _1053: x0 => x0.changedTouches,
      _1056: x0 => x0.clientX,
      _1057: x0 => x0.clientY,
      _1115: x0 => x0.width,
      _1116: x0 => x0.height,
      _1136: x0 => new ResizeObserver(x0),
      _1139: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._1139(f,arguments.length,x0,x1) }),
      _1147: x0 => x0.length,
      _1154: x0 => x0.language,
      _1155: x0 => x0.script,
      _1156: x0 => x0.region,
      _1186: () => globalThis.window.FinalizationRegistry,
      _1197: x0 => x0.hostElement,
      _1198: x0 => x0.viewConstraints,
      _1205: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1205(f,arguments.length,x0) }),
      _1206: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1206(f,arguments.length,x0) }),
      _1207: (x0,x1) => ({addView: x0,removeView: x1}),
      _1210: x0 => x0.loader,
      _1211: () => globalThis._flutter,
      _1212: (x0,x1) => x0.didCreateEngineInitializer(x1),
      _1213: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1213(f,arguments.length,x0) }),
      _1214: (module,f) => finalizeWrapper(f, function() { return module.exports._1214(f,arguments.length) }),
      _1215: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      _1218: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1218(f,arguments.length,x0) }),
      _1219: x0 => ({runApp: x0}),
      _1221: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._1221(f,arguments.length,x0,x1) }),
      _1222: x0 => new Promise(x0),
      _1223: x0 => x0.length,
      _1285: Date.now,
      _1287: s => new Date(s * 1000).getTimezoneOffset() * 60,
      _1288: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      _1292: () => {
        // On browsers return `globalThis.location.href`
        if (globalThis.location != null) {
          return globalThis.location.href;
        }
        return null;
      },
      _1309: s => JSON.stringify(s),
      _1310: s => printToConsole(s),
      _1311: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      _1312: (o, p, r) => o.replaceAll(p, () => r),
      _1314: Function.prototype.call.bind(String.prototype.toLowerCase),
      _1315: s => s.toUpperCase(),
      _1316: s => s.trim(),
      _1317: s => s.trimLeft(),
      _1318: s => s.trimRight(),
      _1319: (string, times) => string.repeat(times),
      _1320: Function.prototype.call.bind(String.prototype.indexOf),
      _1321: (s, p, i) => s.lastIndexOf(p, i),
      _1322: (string, token) => string.split(token),
      _1323: Object.is,
      _1328: (o, c) => o instanceof c,
      _1383: x0 => new Array(x0),
      _1385: x0 => x0.length,
      _1387: (x0,x1) => x0[x1],
      _1388: (x0,x1,x2) => { x0[x1] = x2 },
      _1391: (x0,x1,x2) => new DataView(x0,x1,x2),
      _1393: x0 => new Int8Array(x0),
      _1394: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      _1396: x0 => new Uint8ClampedArray(x0),
      _1398: x0 => new Int16Array(x0),
      _1400: x0 => new Uint16Array(x0),
      _1402: x0 => new Int32Array(x0),
      _1404: x0 => new Uint32Array(x0),
      _1406: x0 => new Float32Array(x0),
      _1408: x0 => new Float64Array(x0),
      _1432: x0 => x0.random(),
      _1435: () => globalThis.Math,
      _1448: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      _1449: (handle) => clearTimeout(handle),
      _1452: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      _1454: () => new Error().stack,
      _1455: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      _1456: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      _1457: (x0,x1) => x0.exec(x1),
      _1458: (x0,x1) => x0.test(x1),
      _1461: o => o === undefined,
      _1463: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      _1466: o => o instanceof RegExp,
      _1467: (l, r) => l === r,
      _1468: o => o,
      _1469: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      _1470: o => o,
      _1471: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      _1472: o => o,
      _1473: b => !!b,
      _1474: o => o.length,
      _1476: (o, i) => o[i],
      _1477: f => f.dartFunction,
      _1478: () => ({}),
      _1479: () => [],
      _1481: () => globalThis,
      _1482: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      _1484: (o, p) => o[p],
      _1485: (o, p, v) => o[p] = v,
      _1488: o => String(o),
      _1489: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      _1490: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1490(f,arguments.length,x0) }),
      _1491: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._1491(f,arguments.length,x0,x1) }),
      _1492: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      _1493: o => [o],
      _1494: (o0, o1) => [o0, o1],
      _1495: (o0, o1, o2) => [o0, o1, o2],
      _1496: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      _1497: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      _1498: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      _1499: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      _1508: x0 => new ArrayBuffer(x0),
      _1511: x0 => x0.index,
      _1513: x0 => x0.flags,
      _1514: x0 => x0.multiline,
      _1515: x0 => x0.ignoreCase,
      _1516: x0 => x0.unicode,
      _1517: x0 => x0.dotAll,
      _1518: (x0,x1) => { x0.lastIndex = x1 },
      _1519: (o, p) => p in o,
      _1520: (o, p) => o[p],
      _1521: (o, p, v) => o[p] = v,
      _1568: (x0,x1) => x0.createElement(x1),
      _1569: (x0,x1) => x0.append(x1),
      _1570: (x0,x1) => x0.querySelectorAll(x1),
      _1571: (x0,x1) => x0.item(x1),
      _1572: (x0,x1) => x0.getAttribute(x1),
      _1574: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _1575: (x0,x1) => x0.closest(x1),
      _1576: (x0,x1) => x0.querySelector(x1),
      _1577: (x0,x1) => x0.item(x1),
      _1579: (x0,x1) => x0.hasAttribute(x1),
      _1580: (x0,x1,x2) => x0.prompt(x1,x2),
      _1581: (x0,x1) => x0.item(x1),
      _1586: (x0,x1) => x0.appendChild(x1),
      _1587: x0 => x0.click(),
      _1588: x0 => x0.remove(),
      _1590: x0 => x0.preventDefault(),
      _1591: (x0,x1) => x0.confirm(x1),
      _1593: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _1605: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _1613: x0 => x0.getBoundingClientRect(),
      _1632: x0 => new BroadcastChannel(x0),
      _1633: (x0,x1) => x0.getElementById(x1),
      _1655: (x0,x1) => x0.getItem(x1),
      _1656: (x0,x1,x2) => x0.setItem(x1,x2),
      _1658: (x0,x1) => x0.contains(x1),
      _1659: (x0,x1) => x0.postMessage(x1),
      _1661: (x0,x1) => x0.querySelector(x1),
      _1662: (x0,x1) => x0.removeItem(x1),
      _1663: (x0,x1) => x0.writeText(x1),
      _1664: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1664(f,arguments.length,x0) }),
      _1665: x0 => x0.print(),
      _1666: () => new XMLHttpRequest(),
      _1669: (x0,x1,x2) => x0.setRequestHeader(x1,x2),
      _1670: (x0,x1) => x0.send(x1),
      _1671: x0 => x0.send(),
      _1673: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1673(f,arguments.length,x0) }),
      _1675: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      _1676: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      _1678: x0 => x0.stopPropagation(),
      _1687: (x0,x1) => x0.createTextNode(x1),
      _1722: (x0,x1) => x0.getContext(x1),
      _1872: (x0,x1) => x0.querySelectorAll(x1),
      _1881: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1881(f,arguments.length,x0) }),
      _1882: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1882(f,arguments.length,x0) }),
      _1883: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1883(f,arguments.length,x0) }),
      _1884: x0 => ({passive: x0}),
      _1885: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1885(f,arguments.length,x0) }),
      _1886: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1886(f,arguments.length,x0) }),
      _1887: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1887(f,arguments.length,x0) }),
      _1888: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1888(f,arguments.length,x0) }),
      _1895: (x0,x1) => x0.querySelectorAll(x1),
      _1900: (x0,x1) => x0.cloneNode(x1),
      _1901: x0 => x0.decode(),
      _1902: (x0,x1,x2,x3,x4,x5) => x0.drawImage(x1,x2,x3,x4,x5),
      _1903: (x0,x1) => x0.toDataURL(x1),
      _1904: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1904(f,arguments.length,x0) }),
      _1905: (x0,x1,x2) => x0.open(x1,x2),
      _1906: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1906(f,arguments.length,x0) }),
      _1907: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1907(f,arguments.length,x0) }),
      _1908: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1908(f,arguments.length,x0) }),
      _1909: () => new FormData(),
      _1910: (x0,x1,x2) => x0.append(x1,x2),
      _1911: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1911(f,arguments.length,x0) }),
      _1912: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1912(f,arguments.length,x0) }),
      _1913: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1913(f,arguments.length,x0) }),
      _1918: o => o instanceof Array,
      _1921: (a, l) => a.length = l,
      _1924: (a, s) => a.join(s),
      _1928: a => a.length,
      _1929: (a, l) => a.length = l,
      _1930: (a, i) => a[i],
      _1936: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _1937: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _1938: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _1939: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _1940: o => o instanceof Uint8ClampedArray,
      _1941: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _1942: o => o instanceof Uint16Array,
      _1943: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _1944: o => o instanceof Int16Array,
      _1945: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _1946: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _1947: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _1948: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _1949: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _1952: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _1953: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _1954: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _1955: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _1956: (a, i) => a.push(i),
      _1957: (t, s) => t.set(s),
      _1959: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _1961: o => o.buffer,
      _1962: o => o.byteOffset,
      _1963: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _1964: (b, o) => new DataView(b, o),
      _1965: (b, o, l) => new DataView(b, o, l),
      _1966: Function.prototype.call.bind(DataView.prototype.getUint8),
      _1967: Function.prototype.call.bind(DataView.prototype.setUint8),
      _1968: Function.prototype.call.bind(DataView.prototype.getInt8),
      _1969: Function.prototype.call.bind(DataView.prototype.setInt8),
      _1970: Function.prototype.call.bind(DataView.prototype.getUint16),
      _1971: Function.prototype.call.bind(DataView.prototype.setUint16),
      _1972: Function.prototype.call.bind(DataView.prototype.getInt16),
      _1973: Function.prototype.call.bind(DataView.prototype.setInt16),
      _1974: Function.prototype.call.bind(DataView.prototype.getUint32),
      _1975: Function.prototype.call.bind(DataView.prototype.setUint32),
      _1976: Function.prototype.call.bind(DataView.prototype.getInt32),
      _1977: Function.prototype.call.bind(DataView.prototype.setInt32),
      _1982: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _1983: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _1984: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _1985: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _1986: Function.prototype.call.bind(Number.prototype.toString),
      _1987: Function.prototype.call.bind(BigInt.prototype.toString),
      _1988: Function.prototype.call.bind(Number.prototype.toString),
      _1989: (d, digits) => d.toFixed(digits),
      _2062: (x0,x1) => { x0.onerror = x1 },
      _2064: (x0,x1) => { x0.onload = x1 },
      _2066: (x0,x1) => { x0.ontimeout = x1 },
      _2076: (x0,x1) => { x0.timeout = x1 },
      _2081: x0 => x0.status,
      _2086: x0 => x0.responseText,
      _2115: x0 => x0.length,
      _2129: (x0,x1) => { x0.title = x1 },
      _2144: (x0,x1) => { x0.draggable = x1 },
      _2160: x0 => x0.style,
      _2413: x0 => x0.content,
      _2519: (x0,x1) => { x0.download = x1 },
      _2544: (x0,x1) => { x0.href = x1 },
      _2591: (x0,x1) => { x0.src = x1 },
      _3072: (x0,x1) => { x0.htmlFor = x1 },
      _3091: x0 => x0.checked,
      _3092: (x0,x1) => { x0.checked = x1 },
      _3098: x0 => x0.files,
      _3116: (x0,x1) => { x0.max = x1 },
      _3120: (x0,x1) => { x0.min = x1 },
      _3126: (x0,x1) => { x0.name = x1 },
      _3130: (x0,x1) => { x0.placeholder = x1 },
      _3131: x0 => x0.readOnly,
      _3132: (x0,x1) => { x0.readOnly = x1 },
      _3134: (x0,x1) => { x0.required = x1 },
      _3140: (x0,x1) => { x0.step = x1 },
      _3142: (x0,x1) => { x0.type = x1 },
      _3145: x0 => x0.value,
      _3146: (x0,x1) => { x0.value = x1 },
      _3180: (x0,x1) => { x0.disabled = x1 },
      _3195: (x0,x1) => { x0.type = x1 },
      _3229: x0 => x0.options,
      _3235: x0 => x0.value,
      _3254: (x0,x1) => { x0.selected = x1 },
      _3256: (x0,x1) => { x0.value = x1 },
      _3258: (x0,x1) => { x0.text = x1 },
      _3288: (x0,x1) => { x0.rows = x1 },
      _3294: x0 => x0.value,
      _3295: (x0,x1) => { x0.value = x1 },
      _3437: x0 => x0.width,
      _3438: (x0,x1) => { x0.width = x1 },
      _3439: x0 => x0.height,
      _3440: (x0,x1) => { x0.height = x1 },
      _3848: () => globalThis.window,
      _3885: x0 => x0.location,
      _3904: x0 => x0.navigator,
      _4168: x0 => x0.localStorage,
      _4176: (x0,x1) => { x0.href = x1 },
      _4177: x0 => x0.origin,
      _4186: x0 => x0.pathname,
      _4270: x0 => x0.clipboard,
      _6392: x0 => x0.target,
      _6440: x0 => x0.length,
      _6442: x0 => x0.length,
      _6482: x0 => x0.parentNode,
      _6491: x0 => x0.textContent,
      _6492: (x0,x1) => { x0.textContent = x1 },
      _6496: () => globalThis.document,
      _6574: x0 => x0.body,
      _6576: x0 => x0.head,
      _6898: x0 => x0.tagName,
      _6900: (x0,x1) => { x0.id = x1 },
      _6902: (x0,x1) => { x0.className = x1 },
      _6903: x0 => x0.classList,
      _6913: x0 => x0.scrollWidth,
      _6914: x0 => x0.scrollHeight,
      _6917: x0 => x0.clientWidth,
      _6918: x0 => x0.clientHeight,
      _6923: x0 => x0.innerHTML,
      _6924: (x0,x1) => { x0.innerHTML = x1 },
      _6925: x0 => x0.outerHTML,
      _6927: x0 => x0.children,
      _7228: x0 => x0.clientX,
      _7229: x0 => x0.clientY,
      _7230: x0 => x0.ctrlKey,
      _7231: x0 => x0.shiftKey,
      _7233: x0 => x0.metaKey,
      _7234: x0 => x0.button,
      _7295: x0 => x0.deltaY,
      _7327: x0 => x0.key,
      _7330: x0 => x0.ctrlKey,
      _7331: x0 => x0.shiftKey,
      _7333: x0 => x0.metaKey,
      _8438: x0 => x0.length,
      _10959: (x0,x1) => { x0.cssText = x1 },
      _11015: (x0,x1) => { x0.background = x1 },
      _11023: (x0,x1) => { x0.backgroundColor = x1 },
      _11265: (x0,x1) => { x0.color = x1 },
      _11337: (x0,x1) => { x0.cursor = x1 },
      _11347: (x0,x1) => { x0.display = x1 },
      _11379: (x0,x1) => { x0.flex = x1 },
      _11423: (x0,x1) => { x0.fontSize = x1 },
      _11511: (x0,x1) => { x0.height = x1 },
      _11567: (x0,x1) => { x0.left = x1 },
      _11597: (x0,x1) => { x0.margin = x1 },
      _11605: (x0,x1) => { x0.marginBottom = x1 },
      _11683: (x0,x1) => { x0.maxWidth = x1 },
      _11693: (x0,x1) => { x0.minWidth = x1 },
      _11729: (x0,x1) => { x0.outline = x1 },
      _11733: (x0,x1) => { x0.outlineOffset = x1 },
      _11837: (x0,x1) => { x0.position = x1 },
      _12129: (x0,x1) => { x0.top = x1 },
      _12157: (x0,x1) => { x0.userSelect = x1 },
      _12175: (x0,x1) => { x0.visibility = x1 },
      _12201: (x0,x1) => { x0.width = x1 },
      _12914: x0 => x0.width,
      _12916: x0 => x0.height,

    };

    const baseImports = {
      dart2wasm: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    const jsStringPolyfill = {
      "charCodeAt": (s, i) => s.charCodeAt(i),
      "compare": (s1, s2) => {
        if (s1 < s2) return -1;
        if (s1 > s2) return 1;
        return 0;
      },
      "concat": (s1, s2) => s1 + s2,
      "equals": (s1, s2) => s1 === s2,
      "fromCharCode": (i) => String.fromCharCode(i),
      "length": (s) => s.length,
      "substring": (s, a, b) => s.substring(a, b),
      "fromCharCodeArray": (a, start, end) => {
        if (end <= start) return '';

        const read = dartInstance.exports.$wasmI16ArrayGet;
        let result = '';
        let index = start;
        const chunkLength = Math.min(end - index, 500);
        let array = new Array(chunkLength);
        while (index < end) {
          const newChunkLength = Math.min(end - index, 500);
          for (let i = 0; i < newChunkLength; i++) {
            array[i] = read(a, index++);
          }
          if (newChunkLength < chunkLength) {
            array = array.slice(0, newChunkLength);
          }
          result += String.fromCharCode(...array);
        }
        return result;
      },
      "intoCharCodeArray": (s, a, start) => {
        if (s === '') return 0;

        const write = dartInstance.exports.$wasmI16ArraySet;
        for (var i = 0; i < s.length; ++i) {
          write(a, start++, s.charCodeAt(i));
        }
        return s.length;
      },
      "test": (s) => typeof s == "string",
    };


    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
      "wasm:js-string": jsStringPolyfill,
    });
    dartInstance.exports.$setThisModule(dartInstance);

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
