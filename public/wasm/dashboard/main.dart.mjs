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
      _216: () => new Array(),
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
      _1289: () => typeof dartUseDateNowForTicks !== "undefined",
      _1290: () => 1000 * performance.now(),
      _1291: () => Date.now(),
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
      _1313: (o, p, r) => o.replace(p, () => r),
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
      _1327: (o, t) => typeof o === t,
      _1328: (o, c) => o instanceof c,
      _1329: o => Object.keys(o),
      _1331: (o) => {
        const typeofValue = typeof o;
        return (typeofValue === 'object') ||
            typeofValue === 'function';
      },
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
      _1450: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      _1451: (handle) => clearInterval(handle),
      _1452: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      _1453: () => Date.now(),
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
      _1465: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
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
      _1504: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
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
      _1570: (x0,x1) => x0.getItem(x1),
      _1571: (x0,x1,x2) => x0.setItem(x1,x2),
      _1572: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1572(f,arguments.length,x0) }),
      _1573: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _1574: (x0,x1) => x0.getContext(x1),
      _1575: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _1576: x0 => x0.beginPath(),
      _1577: (x0,x1,x2,x3,x4,x5) => x0.arc(x1,x2,x3,x4,x5),
      _1578: x0 => x0.fill(),
      _1579: (x0,x1,x2,x3,x4) => x0.strokeRect(x1,x2,x3,x4),
      _1580: (x0,x1,x2,x3) => x0.fillText(x1,x2,x3),
      _1581: x0 => x0.stroke(),
      _1582: (x0,x1) => x0.querySelector(x1),
      _1583: (x0,x1) => x0.createTextNode(x1),
      _1584: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _1585: (x0,x1,x2) => x0.moveTo(x1,x2),
      _1586: (x0,x1,x2) => x0.lineTo(x1,x2),
      _1587: x0 => x0.closePath(),
      _1588: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _1589: (x0,x1) => x0.item(x1),
      _1590: (x0,x1,x2) => x0.toggle(x1,x2),
      _1591: x0 => x0.preventDefault(),
      _1592: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1592(f,arguments.length,x0) }),
      _1593: x0 => x0.remove(),
      _1594: x0 => x0.reset(),
      _1595: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1595(f,arguments.length,x0) }),
      _1596: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1596(f,arguments.length,x0) }),
      _1597: (x0,x1) => x0.appendChild(x1),
      _1598: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1598(f,arguments.length,x0) }),
      _1599: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1599(f,arguments.length,x0) }),
      _1600: x0 => x0.focus(),
      _1601: (x0,x1) => x0.querySelectorAll(x1),
      _1602: (x0,x1) => x0.item(x1),
      _1603: (x0,x1) => x0.getAttribute(x1),
      _1604: (x0,x1) => x0.contains(x1),
      _1605: (x0,x1) => x0.querySelector(x1),
      _1606: (x0,x1) => x0.getElementById(x1),
      _1607: (x0,x1) => x0.querySelectorAll(x1),
      _1608: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _1609: (x0,x1,x2) => x0.setProperty(x1,x2),
      _1610: (x0,x1) => x0.prompt(x1),
      _1611: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1611(f,arguments.length,x0) }),
      _1612: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1612(f,arguments.length,x0) }),
      _1613: (x0,x1) => x0.add(x1),
      _1614: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1614(f,arguments.length,x0) }),
      _1615: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1615(f,arguments.length,x0) }),
      _1616: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1616(f,arguments.length,x0) }),
      _1617: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1617(f,arguments.length,x0) }),
      _1618: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1618(f,arguments.length,x0) }),
      _1619: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1619(f,arguments.length,x0) }),
      _1620: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1620(f,arguments.length,x0) }),
      _1621: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1621(f,arguments.length,x0) }),
      _1622: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1622(f,arguments.length,x0) }),
      _1623: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1623(f,arguments.length,x0) }),
      _1624: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1624(f,arguments.length,x0) }),
      _1625: (x0,x1) => x0.confirm(x1),
      _1626: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1626(f,arguments.length,x0) }),
      _1627: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1627(f,arguments.length,x0) }),
      _1628: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1628(f,arguments.length,x0) }),
      _1629: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1629(f,arguments.length,x0) }),
      _1630: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1630(f,arguments.length,x0) }),
      _1631: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1631(f,arguments.length,x0) }),
      _1632: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1632(f,arguments.length,x0) }),
      _1633: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1633(f,arguments.length,x0) }),
      _1634: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1634(f,arguments.length,x0) }),
      _1635: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1635(f,arguments.length,x0) }),
      _1636: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1636(f,arguments.length,x0) }),
      _1637: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1637(f,arguments.length,x0) }),
      _1638: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1638(f,arguments.length,x0) }),
      _1639: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1639(f,arguments.length,x0) }),
      _1640: (x0,x1) => x0.closest(x1),
      _1641: (x0,x1) => x0.hasAttribute(x1),
      _1642: (x0,x1,x2) => x0.prompt(x1,x2),
      _1643: (x0,x1) => x0.item(x1),
      _1644: (x0,x1) => ({method: x0,headers: x1}),
      _1645: (x0,x1,x2) => x0.fetch(x1,x2),
      _1646: x0 => x0.blob(),
      _1647: x0 => globalThis.URL.createObjectURL(x0),
      _1648: x0 => x0.click(),
      _1649: x0 => globalThis.URL.revokeObjectURL(x0),
      _1650: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1650(f,arguments.length,x0) }),
      _1651: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1651(f,arguments.length,x0) }),
      _1652: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1652(f,arguments.length,x0) }),
      _1653: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1653(f,arguments.length,x0) }),
      _1654: x0 => ({bubbles: x0}),
      _1655: (x0,x1) => new Event(x0,x1),
      _1656: (x0,x1) => x0.dispatchEvent(x1),
      _1657: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1657(f,arguments.length,x0) }),
      _1658: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1658(f,arguments.length,x0) }),
      _1659: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1659(f,arguments.length,x0) }),
      _1660: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1660(f,arguments.length,x0) }),
      _1661: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1661(f,arguments.length,x0) }),
      _1662: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _1663: (x0,x1,x2) => x0.setData(x1,x2),
      _1664: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1664(f,arguments.length,x0) }),
      _1665: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1665(f,arguments.length,x0) }),
      _1666: (x0,x1) => x0.getData(x1),
      _1667: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1667(f,arguments.length,x0) }),
      _1668: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1668(f,arguments.length,x0) }),
      _1669: x0 => x0.getBoundingClientRect(),
      _1670: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1670(f,arguments.length,x0) }),
      _1671: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1671(f,arguments.length,x0) }),
      _1672: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1672(f,arguments.length,x0) }),
      _1673: (x0,x1) => x0.remove(x1),
      _1674: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1674(f,arguments.length,x0) }),
      _1675: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1675(f,arguments.length,x0) }),
      _1676: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1676(f,arguments.length,x0) }),
      _1677: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1677(f,arguments.length,x0) }),
      _1678: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1678(f,arguments.length,x0) }),
      _1679: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1679(f,arguments.length,x0) }),
      _1680: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1680(f,arguments.length,x0) }),
      _1684: (x0,x1) => x0.item(x1),
      _1685: (x0,x1) => x0.removeAttribute(x1),
      _1686: (x0,x1) => x0.removeChild(x1),
      _1687: x0 => new BroadcastChannel(x0),
      _1688: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _1689: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1689(f,arguments.length,x0) }),
      _1690: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1690(f,arguments.length,x0) }),
      _1691: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1691(f,arguments.length,x0) }),
      _1692: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1692(f,arguments.length,x0) }),
      _1693: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1693(f,arguments.length,x0) }),
      _1694: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1694(f,arguments.length,x0) }),
      _1695: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1695(f,arguments.length,x0) }),
      _1696: (x0,x1) => x0.replaceWith(x1),
      _1697: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1697(f,arguments.length,x0) }),
      _1698: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1698(f,arguments.length,x0) }),
      _1699: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1699(f,arguments.length,x0) }),
      _1700: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1700(f,arguments.length,x0) }),
      _1701: x0 => x0.hasChildNodes(),
      _1702: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1702(f,arguments.length,x0) }),
      _1703: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1703(f,arguments.length,x0) }),
      _1704: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1704(f,arguments.length,x0) }),
      _1705: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1705(f,arguments.length,x0) }),
      _1706: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1706(f,arguments.length,x0) }),
      _1707: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1707(f,arguments.length,x0) }),
      _1708: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1708(f,arguments.length,x0) }),
      _1709: (x0,x1) => x0.requestAnimationFrame(x1),
      _1710: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1710(f,arguments.length,x0) }),
      _1711: (x0,x1) => x0.cancelAnimationFrame(x1),
      _1712: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1712(f,arguments.length,x0) }),
      _1713: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1713(f,arguments.length,x0) }),
      _1714: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1714(f,arguments.length,x0) }),
      _1715: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1715(f,arguments.length,x0) }),
      _1716: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1716(f,arguments.length,x0) }),
      _1717: (x0,x1) => x0.toggle(x1),
      _1718: (x0,x1,x2,x3,x4) => x0.createLinearGradient(x1,x2,x3,x4),
      _1719: (x0,x1,x2) => x0.addColorStop(x1,x2),
      _1720: (x0,x1,x2,x3,x4,x5,x6) => x0.createRadialGradient(x1,x2,x3,x4,x5,x6),
      _1721: x0 => x0.save(),
      _1722: x0 => x0.clip(),
      _1723: x0 => x0.restore(),
      _1724: (x0,x1) => x0.measureText(x1),
      _1725: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _1726: (x0,x1,x2,x3,x4,x5,x6,x7) => x0.ellipse(x1,x2,x3,x4,x5,x6,x7),
      _1727: (x0,x1,x2,x3,x4,x5) => x0.roundRect(x1,x2,x3,x4,x5),
      _1728: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1728(f,arguments.length,x0) }),
      _1729: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1729(f,arguments.length,x0) }),
      _1730: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1730(f,arguments.length,x0) }),
      _1731: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1731(f,arguments.length,x0) }),
      _1732: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1732(f,arguments.length,x0) }),
      _1733: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1733(f,arguments.length,x0) }),
      _1734: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1734(f,arguments.length,x0) }),
      _1735: (x0,x1) => x0.contains(x1),
      _1736: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1736(f,arguments.length,x0) }),
      _1737: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1737(f,arguments.length,x0) }),
      _1738: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1738(f,arguments.length,x0) }),
      _1739: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1739(f,arguments.length,x0) }),
      _1740: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1740(f,arguments.length,x0) }),
      _1741: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1741(f,arguments.length,x0) }),
      _1742: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1742(f,arguments.length,x0) }),
      _1743: x0 => x0.now(),
      _1744: (x0,x1,x2,x3,x4,x5,x6) => x0.setTransform(x1,x2,x3,x4,x5,x6),
      _1745: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1745(f,arguments.length,x0) }),
      _1746: (x0,x1) => x0.postMessage(x1),
      _1747: x0 => x0.close(),
      _1748: () => new XMLHttpRequest(),
      _1751: (x0,x1,x2) => x0.setRequestHeader(x1,x2),
      _1752: (x0,x1) => x0.send(x1),
      _1753: x0 => x0.send(),
      _1755: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1755(f,arguments.length,x0) }),
      _1756: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1756(f,arguments.length,x0) }),
      _1757: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      _1758: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      _1760: x0 => x0.stopPropagation(),
      _1763: (x0,x1) => new WebSocket(x0,x1),
      _1764: (x0,x1) => x0.send(x1),
      _1765: (x0,x1,x2) => x0.close(x1,x2),
      _1767: x0 => x0.close(),
      _1768: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1768(f,arguments.length,x0) }),
      _1769: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1769(f,arguments.length,x0) }),
      _1770: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1770(f,arguments.length,x0) }),
      _1771: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1771(f,arguments.length,x0) }),
      _1772: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1772(f,arguments.length,x0) }),
      _1773: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1773(f,arguments.length,x0) }),
      _1774: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1774(f,arguments.length,x0) }),
      _1775: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1775(f,arguments.length,x0) }),
      _1776: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1776(f,arguments.length,x0) }),
      _1777: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1777(f,arguments.length,x0) }),
      _1778: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1778(f,arguments.length,x0) }),
      _1779: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1779(f,arguments.length,x0) }),
      _1780: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1780(f,arguments.length,x0) }),
      _1781: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1781(f,arguments.length,x0) }),
      _1782: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1782(f,arguments.length,x0) }),
      _1783: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1783(f,arguments.length,x0) }),
      _1784: x0 => x0.disconnect(),
      _1785: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._1785(f,arguments.length,x0,x1) }),
      _1786: x0 => new MutationObserver(x0),
      _1787: () => ({}),
      _1788: (x0,x1,x2) => x0.observe(x1,x2),
      _1789: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1789(f,arguments.length,x0) }),
      _1790: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1790(f,arguments.length,x0) }),
      _1791: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1791(f,arguments.length,x0) }),
      _1792: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1792(f,arguments.length,x0) }),
      _1793: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1793(f,arguments.length,x0) }),
      _1794: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1794(f,arguments.length,x0) }),
      _1795: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1795(f,arguments.length,x0) }),
      _1796: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1796(f,arguments.length,x0) }),
      _1797: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1797(f,arguments.length,x0) }),
      _1798: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1798(f,arguments.length,x0) }),
      _1799: (x0,x1) => x0.item(x1),
      _1800: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1800(f,arguments.length,x0) }),
      _1801: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1801(f,arguments.length,x0) }),
      _1802: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1802(f,arguments.length,x0) }),
      _1803: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1803(f,arguments.length,x0) }),
      _1804: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1804(f,arguments.length,x0) }),
      _1805: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1805(f,arguments.length,x0) }),
      _1806: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1806(f,arguments.length,x0) }),
      _1807: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1807(f,arguments.length,x0) }),
      _1808: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1808(f,arguments.length,x0) }),
      _1809: x0 => x0.load(),
      _1810: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1810(f,arguments.length,x0) }),
      _1811: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1811(f,arguments.length,x0) }),
      _1812: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1812(f,arguments.length,x0) }),
      _1813: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1813(f,arguments.length,x0) }),
      _1814: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1814(f,arguments.length,x0) }),
      _1815: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1815(f,arguments.length,x0) }),
      _1816: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1816(f,arguments.length,x0) }),
      _1817: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1817(f,arguments.length,x0) }),
      _1818: (x0,x1,x2) => x0.scale(x1,x2),
      _1819: (x0,x1) => x0.getComputedStyle(x1),
      _1820: (x0,x1) => x0.getPropertyValue(x1),
      _1821: x0 => x0.play(),
      _1822: x0 => x0.pause(),
      _1823: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1823(f,arguments.length,x0) }),
      _1824: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1824(f,arguments.length,x0) }),
      _1825: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1825(f,arguments.length,x0) }),
      _1826: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1826(f,arguments.length,x0) }),
      _1827: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1827(f,arguments.length,x0) }),
      _1828: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1828(f,arguments.length,x0) }),
      _1829: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1829(f,arguments.length,x0) }),
      _1830: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1830(f,arguments.length,x0) }),
      _1831: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1831(f,arguments.length,x0) }),
      _1832: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1832(f,arguments.length,x0) }),
      _1833: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1833(f,arguments.length,x0) }),
      _1834: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1834(f,arguments.length,x0) }),
      _1835: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1835(f,arguments.length,x0) }),
      _1836: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1836(f,arguments.length,x0) }),
      _1837: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1837(f,arguments.length,x0) }),
      _1838: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1838(f,arguments.length,x0) }),
      _1839: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1839(f,arguments.length,x0) }),
      _1840: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1840(f,arguments.length,x0) }),
      _1841: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1841(f,arguments.length,x0) }),
      _1842: (module,f) => finalizeWrapper(f, function() { return module.exports._1842(f,arguments.length) }),
      _1843: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _1844: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1844(f,arguments.length,x0) }),
      _1845: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1845(f,arguments.length,x0) }),
      _1846: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1846(f,arguments.length,x0) }),
      _1847: (x0,x1) => x0.setPointerCapture(x1),
      _1848: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1848(f,arguments.length,x0) }),
      _1849: (x0,x1) => x0.hasPointerCapture(x1),
      _1850: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1850(f,arguments.length,x0) }),
      _1851: (x0,x1) => x0.setLineDash(x1),
      _1852: (x0,x1,x2) => x0.translate(x1,x2),
      _1853: (x0,x1) => x0.rotate(x1),
      _1854: (x0,x1,x2,x3,x4,x5,x6) => x0.bezierCurveTo(x1,x2,x3,x4,x5,x6),
      _1855: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1855(f,arguments.length,x0) }),
      _1856: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1856(f,arguments.length,x0) }),
      _1857: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1857(f,arguments.length,x0) }),
      _1858: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1858(f,arguments.length,x0) }),
      _1859: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1859(f,arguments.length,x0) }),
      _1860: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1860(f,arguments.length,x0) }),
      _1861: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1861(f,arguments.length,x0) }),
      _1862: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1862(f,arguments.length,x0) }),
      _1863: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1863(f,arguments.length,x0) }),
      _1864: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1864(f,arguments.length,x0) }),
      _1865: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1865(f,arguments.length,x0) }),
      _1866: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1866(f,arguments.length,x0) }),
      _1867: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1867(f,arguments.length,x0) }),
      _1868: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1868(f,arguments.length,x0) }),
      _1869: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1869(f,arguments.length,x0) }),
      _1870: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1870(f,arguments.length,x0) }),
      _1871: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1871(f,arguments.length,x0) }),
      _1872: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1872(f,arguments.length,x0) }),
      _1873: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1873(f,arguments.length,x0) }),
      _1874: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1874(f,arguments.length,x0) }),
      _1875: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1875(f,arguments.length,x0) }),
      _1879: (x0,x1) => x0.error(x1),
      _1880: (x0,x1) => x0.enable(x1),
      _1881: (x0,x1,x2) => x0.blendFunc(x1,x2),
      _1882: (x0,x1,x2) => x0.getUniformLocation(x1,x2),
      _1883: x0 => x0.createBuffer(),
      _1884: (x0,x1,x2) => x0.bindBuffer(x1,x2),
      _1885: (x0,x1,x2,x3) => x0.bufferData(x1,x2,x3),
      _1886: (x0,x1,x2,x3,x4) => x0.viewport(x1,x2,x3,x4),
      _1887: (x0,x1,x2,x3,x4) => x0.clearColor(x1,x2,x3,x4),
      _1888: (x0,x1) => x0.clear(x1),
      _1889: x0 => x0.createTexture(),
      _1890: (x0,x1,x2) => x0.bindTexture(x1,x2),
      _1891: (x0,x1,x2,x3,x4,x5,x6) => x0.texImage2D(x1,x2,x3,x4,x5,x6),
      _1892: (x0,x1,x2,x3) => x0.texParameteri(x1,x2,x3),
      _1893: (x0,x1) => x0.useProgram(x1),
      _1894: (x0,x1,x2,x3) => x0.uniformMatrix4fv(x1,x2,x3),
      _1895: (x0,x1) => x0.activeTexture(x1),
      _1896: (x0,x1,x2) => x0.uniform1i(x1,x2),
      _1897: (x0,x1,x2,x3,x4,x5) => x0.uniform4f(x1,x2,x3,x4,x5),
      _1898: (x0,x1) => x0.enableVertexAttribArray(x1),
      _1899: (x0,x1,x2,x3,x4,x5,x6) => x0.vertexAttribPointer(x1,x2,x3,x4,x5,x6),
      _1900: (x0,x1,x2,x3) => x0.drawArrays(x1,x2,x3),
      _1901: x0 => x0.createProgram(),
      _1902: (x0,x1,x2) => x0.attachShader(x1,x2),
      _1903: (x0,x1) => x0.linkProgram(x1),
      _1904: (x0,x1,x2) => x0.getProgramParameter(x1,x2),
      _1905: (x0,x1) => x0.getProgramInfoLog(x1),
      _1906: (x0,x1) => x0.createShader(x1),
      _1907: (x0,x1,x2) => x0.shaderSource(x1,x2),
      _1908: (x0,x1) => x0.compileShader(x1),
      _1909: (x0,x1,x2) => x0.getShaderParameter(x1,x2),
      _1910: (x0,x1) => x0.getShaderInfoLog(x1),
      _1911: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.texImage2D(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      _1912: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1912(f,arguments.length,x0) }),
      _1913: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1913(f,arguments.length,x0) }),
      _1914: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1914(f,arguments.length,x0) }),
      _1915: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1915(f,arguments.length,x0) }),
      _1916: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1916(f,arguments.length,x0) }),
      _1917: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1917(f,arguments.length,x0) }),
      _1918: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1918(f,arguments.length,x0) }),
      _1919: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1919(f,arguments.length,x0) }),
      _1920: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1920(f,arguments.length,x0) }),
      _1921: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1921(f,arguments.length,x0) }),
      _1922: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1922(f,arguments.length,x0) }),
      _1923: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1923(f,arguments.length,x0) }),
      _1924: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1924(f,arguments.length,x0) }),
      _1925: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1925(f,arguments.length,x0) }),
      _1926: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1926(f,arguments.length,x0) }),
      _1927: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1927(f,arguments.length,x0) }),
      _1928: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1928(f,arguments.length,x0) }),
      _1929: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1929(f,arguments.length,x0) }),
      _1930: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1930(f,arguments.length,x0) }),
      _1931: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1931(f,arguments.length,x0) }),
      _1932: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1932(f,arguments.length,x0) }),
      _1933: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1933(f,arguments.length,x0) }),
      _1934: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1934(f,arguments.length,x0) }),
      _1935: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1935(f,arguments.length,x0) }),
      _1936: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1936(f,arguments.length,x0) }),
      _1937: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1937(f,arguments.length,x0) }),
      _1938: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1938(f,arguments.length,x0) }),
      _1939: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1939(f,arguments.length,x0) }),
      _1940: (x0,x1) => x0.removeItem(x1),
      _1941: (x0,x1,x2) => x0.open(x1,x2),
      _1942: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1942(f,arguments.length,x0) }),
      _1943: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1943(f,arguments.length,x0) }),
      _1944: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1944(f,arguments.length,x0) }),
      _1945: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1945(f,arguments.length,x0) }),
      _1946: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1946(f,arguments.length,x0) }),
      _1947: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1947(f,arguments.length,x0) }),
      _1948: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1948(f,arguments.length,x0) }),
      _1949: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1949(f,arguments.length,x0) }),
      _1950: (x0,x1) => x0.alert(x1),
      _1951: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1951(f,arguments.length,x0) }),
      _1952: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1952(f,arguments.length,x0) }),
      _1953: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1953(f,arguments.length,x0) }),
      _1954: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1954(f,arguments.length,x0) }),
      _1955: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1955(f,arguments.length,x0) }),
      _1956: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1956(f,arguments.length,x0) }),
      _1957: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1957(f,arguments.length,x0) }),
      _1958: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1958(f,arguments.length,x0) }),
      _1959: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1959(f,arguments.length,x0) }),
      _1960: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1960(f,arguments.length,x0) }),
      _1961: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1961(f,arguments.length,x0) }),
      _1962: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1962(f,arguments.length,x0) }),
      _1963: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1963(f,arguments.length,x0) }),
      _1964: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1964(f,arguments.length,x0) }),
      _1965: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1965(f,arguments.length,x0) }),
      _1966: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1966(f,arguments.length,x0) }),
      _1967: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1967(f,arguments.length,x0) }),
      _1968: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1968(f,arguments.length,x0) }),
      _1969: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1969(f,arguments.length,x0) }),
      _1970: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1970(f,arguments.length,x0) }),
      _1971: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1971(f,arguments.length,x0) }),
      _1972: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1972(f,arguments.length,x0) }),
      _1973: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1973(f,arguments.length,x0) }),
      _1974: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1974(f,arguments.length,x0) }),
      _1975: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1975(f,arguments.length,x0) }),
      _1976: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1976(f,arguments.length,x0) }),
      _1977: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1977(f,arguments.length,x0) }),
      _1978: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1978(f,arguments.length,x0) }),
      _1979: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1979(f,arguments.length,x0) }),
      _1980: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1980(f,arguments.length,x0) }),
      _1981: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1981(f,arguments.length,x0) }),
      _1982: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1982(f,arguments.length,x0) }),
      _1983: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1983(f,arguments.length,x0) }),
      _1984: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1984(f,arguments.length,x0) }),
      _1985: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1985(f,arguments.length,x0) }),
      _1986: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1986(f,arguments.length,x0) }),
      _1987: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1987(f,arguments.length,x0) }),
      _1988: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1988(f,arguments.length,x0) }),
      _1989: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1989(f,arguments.length,x0) }),
      _1990: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1990(f,arguments.length,x0) }),
      _1991: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1991(f,arguments.length,x0) }),
      _1992: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1992(f,arguments.length,x0) }),
      _1993: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1993(f,arguments.length,x0) }),
      _1994: (x0,x1,x2) => x0.createElementNS(x1,x2),
      _1995: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1995(f,arguments.length,x0) }),
      _1996: x0 => x0.reload(),
      _1997: x0 => x0.print(),
      _1998: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1998(f,arguments.length,x0) }),
      _1999: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1999(f,arguments.length,x0) }),
      _2000: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2000(f,arguments.length,x0) }),
      _2001: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2001(f,arguments.length,x0) }),
      _2002: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2002(f,arguments.length,x0) }),
      _2003: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2003(f,arguments.length,x0) }),
      _2004: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2004(f,arguments.length,x0) }),
      _2005: (x0,x1) => x0.namedItem(x1),
      _2006: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2006(f,arguments.length,x0) }),
      _2007: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2007(f,arguments.length,x0) }),
      _2008: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2008(f,arguments.length,x0) }),
      _2009: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2009(f,arguments.length,x0) }),
      _2010: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2010(f,arguments.length,x0) }),
      _2011: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2011(f,arguments.length,x0) }),
      _2012: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2012(f,arguments.length,x0) }),
      _2013: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2013(f,arguments.length,x0) }),
      _2014: (x0,x1) => x0.removeProperty(x1),
      _2015: x0 => x0.scrollIntoView(),
      _2016: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2016(f,arguments.length,x0) }),
      _2017: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2017(f,arguments.length,x0) }),
      _2018: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2018(f,arguments.length,x0) }),
      _2019: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2019(f,arguments.length,x0) }),
      _2020: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2020(f,arguments.length,x0) }),
      _2021: x0 => ({once: x0}),
      _2022: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2022(f,arguments.length,x0) }),
      _2023: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2023(f,arguments.length,x0) }),
      _2024: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2024(f,arguments.length,x0) }),
      _2025: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2025(f,arguments.length,x0) }),
      _2026: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2026(f,arguments.length,x0) }),
      _2027: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2027(f,arguments.length,x0) }),
      _2028: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2028(f,arguments.length,x0) }),
      _2029: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _2030: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2030(f,arguments.length,x0) }),
      _2031: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2031(f,arguments.length,x0) }),
      _2032: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2032(f,arguments.length,x0) }),
      _2033: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2033(f,arguments.length,x0) }),
      _2034: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _2036: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2036(f,arguments.length,x0) }),
      _2037: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2037(f,arguments.length,x0) }),
      _2038: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2038(f,arguments.length,x0) }),
      _2039: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2039(f,arguments.length,x0) }),
      _2040: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2040(f,arguments.length,x0) }),
      _2048: x0 => new CustomEvent(x0),
      _2049: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2049(f,arguments.length,x0) }),
      _2050: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2050(f,arguments.length,x0) }),
      _2051: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2051(f,arguments.length,x0) }),
      _2052: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2052(f,arguments.length,x0) }),
      _2053: (x0,x1) => x0.querySelectorAll(x1),
      _2054: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2054(f,arguments.length,x0) }),
      _2055: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2055(f,arguments.length,x0) }),
      _2056: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2056(f,arguments.length,x0) }),
      _2057: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2057(f,arguments.length,x0) }),
      _2062: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2062(f,arguments.length,x0) }),
      _2063: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2063(f,arguments.length,x0) }),
      _2064: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2064(f,arguments.length,x0) }),
      _2065: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2065(f,arguments.length,x0) }),
      _2066: () => new FormData(),
      _2067: (x0,x1,x2) => x0.append(x1,x2),
      _2068: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2068(f,arguments.length,x0) }),
      _2069: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2069(f,arguments.length,x0) }),
      _2070: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2070(f,arguments.length,x0) }),
      _2074: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2074(f,arguments.length,x0) }),
      _2075: o => o instanceof Array,
      _2078: (a, l) => a.length = l,
      _2080: (a, i) => a.splice(i, 1),
      _2081: (a, s) => a.join(s),
      _2084: (a, b) => a == b ? 0 : (a > b ? 1 : -1),
      _2085: a => a.length,
      _2086: (a, l) => a.length = l,
      _2087: (a, i) => a[i],
      _2088: (a, i, v) => a[i] = v,
      _2090: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _2093: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _2094: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _2095: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _2096: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _2097: o => o instanceof Uint8ClampedArray,
      _2098: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _2099: o => o instanceof Uint16Array,
      _2100: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _2101: o => o instanceof Int16Array,
      _2102: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _2103: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _2104: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _2105: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _2106: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _2109: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _2110: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _2111: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _2112: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _2113: (a, i) => a.push(i),
      _2114: (t, s) => t.set(s),
      _2116: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _2118: o => o.buffer,
      _2119: o => o.byteOffset,
      _2120: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _2121: (b, o) => new DataView(b, o),
      _2122: (b, o, l) => new DataView(b, o, l),
      _2123: Function.prototype.call.bind(DataView.prototype.getUint8),
      _2124: Function.prototype.call.bind(DataView.prototype.setUint8),
      _2125: Function.prototype.call.bind(DataView.prototype.getInt8),
      _2126: Function.prototype.call.bind(DataView.prototype.setInt8),
      _2127: Function.prototype.call.bind(DataView.prototype.getUint16),
      _2128: Function.prototype.call.bind(DataView.prototype.setUint16),
      _2129: Function.prototype.call.bind(DataView.prototype.getInt16),
      _2130: Function.prototype.call.bind(DataView.prototype.setInt16),
      _2131: Function.prototype.call.bind(DataView.prototype.getUint32),
      _2132: Function.prototype.call.bind(DataView.prototype.setUint32),
      _2133: Function.prototype.call.bind(DataView.prototype.getInt32),
      _2134: Function.prototype.call.bind(DataView.prototype.setInt32),
      _2139: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _2140: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _2141: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _2142: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _2143: Function.prototype.call.bind(Number.prototype.toString),
      _2144: Function.prototype.call.bind(BigInt.prototype.toString),
      _2145: Function.prototype.call.bind(Number.prototype.toString),
      _2146: (d, digits) => d.toFixed(digits),
      _2149: (d, precision) => d.toPrecision(precision),
      _2219: (x0,x1) => { x0.onerror = x1 },
      _2221: (x0,x1) => { x0.onload = x1 },
      _2223: (x0,x1) => { x0.ontimeout = x1 },
      _2233: (x0,x1) => { x0.timeout = x1 },
      _2238: x0 => x0.status,
      _2243: x0 => x0.responseText,
      _2272: x0 => x0.length,
      _2286: (x0,x1) => { x0.title = x1 },
      _2294: (x0,x1) => { x0.hidden = x1 },
      _2307: (x0,x1) => { x0.innerText = x1 },
      _2315: x0 => x0.offsetWidth,
      _2316: x0 => x0.offsetHeight,
      _2317: x0 => x0.style,
      _2458: (x0,x1) => { x0.onwheel = x1 },
      _2480: (x0,x1) => { x0.onpointerdown = x1 },
      _2482: (x0,x1) => { x0.onpointermove = x1 },
      _2514: x0 => x0.dataset,
      _2520: (x0,x1) => { x0.tabIndex = x1 },
      _2522: (x0,x1,x2) => { x0[x1] = x2 },
      _2570: x0 => x0.content,
      _2674: (x0,x1) => { x0.target = x1 },
      _2676: (x0,x1) => { x0.download = x1 },
      _2680: (x0,x1) => { x0.rel = x1 },
      _2701: (x0,x1) => { x0.href = x1 },
      _2732: (x0,x1) => { x0.src = x1 },
      _2746: (x0,x1) => { x0.alt = x1 },
      _2748: (x0,x1) => { x0.src = x1 },
      _2772: (x0,x1) => { x0.loading = x1 },
      _2793: (x0,x1) => { x0.src = x1 },
      _2800: (x0,x1) => { x0.allow = x1 },
      _2921: (x0,x1) => { x0.src = x1 },
      _2929: (x0,x1) => { x0.preload = x1 },
      _2933: x0 => x0.currentTime,
      _2934: (x0,x1) => { x0.currentTime = x1 },
      _2935: x0 => x0.duration,
      _2936: x0 => x0.paused,
      _2947: (x0,x1) => { x0.autoplay = x1 },
      _2951: (x0,x1) => { x0.controls = x1 },
      _2955: (x0,x1) => { x0.muted = x1 },
      _3225: x0 => x0.elements,
      _3229: (x0,x1) => { x0.htmlFor = x1 },
      _3245: (x0,x1) => { x0.autocomplete = x1 },
      _3248: x0 => x0.checked,
      _3249: (x0,x1) => { x0.checked = x1 },
      _3253: (x0,x1) => { x0.disabled = x1 },
      _3255: x0 => x0.files,
      _3273: (x0,x1) => { x0.max = x1 },
      _3275: (x0,x1) => { x0.maxLength = x1 },
      _3277: (x0,x1) => { x0.min = x1 },
      _3282: x0 => x0.name,
      _3283: (x0,x1) => { x0.name = x1 },
      _3287: (x0,x1) => { x0.placeholder = x1 },
      _3288: x0 => x0.readOnly,
      _3289: (x0,x1) => { x0.readOnly = x1 },
      _3291: (x0,x1) => { x0.required = x1 },
      _3297: (x0,x1) => { x0.step = x1 },
      _3298: x0 => x0.type,
      _3299: (x0,x1) => { x0.type = x1 },
      _3302: x0 => x0.value,
      _3303: (x0,x1) => { x0.value = x1 },
      _3314: x0 => x0.selectionStart,
      _3337: (x0,x1) => { x0.disabled = x1 },
      _3352: (x0,x1) => { x0.type = x1 },
      _3386: x0 => x0.options,
      _3390: x0 => x0.selectedIndex,
      _3391: (x0,x1) => { x0.selectedIndex = x1 },
      _3392: x0 => x0.value,
      _3393: (x0,x1) => { x0.value = x1 },
      _3411: (x0,x1) => { x0.selected = x1 },
      _3412: x0 => x0.value,
      _3413: (x0,x1) => { x0.value = x1 },
      _3415: (x0,x1) => { x0.text = x1 },
      _3433: (x0,x1) => { x0.maxLength = x1 },
      _3436: x0 => x0.name,
      _3437: (x0,x1) => { x0.name = x1 },
      _3439: (x0,x1) => { x0.placeholder = x1 },
      _3443: (x0,x1) => { x0.required = x1 },
      _3445: (x0,x1) => { x0.rows = x1 },
      _3451: x0 => x0.value,
      _3452: (x0,x1) => { x0.value = x1 },
      _3538: x0 => x0.open,
      _3574: x0 => x0.content,
      _3594: x0 => x0.width,
      _3595: (x0,x1) => { x0.width = x1 },
      _3596: x0 => x0.height,
      _3597: (x0,x1) => { x0.height = x1 },
      _3634: (x0,x1) => { x0.globalAlpha = x1 },
      _3642: (x0,x1) => { x0.strokeStyle = x1 },
      _3644: (x0,x1) => { x0.fillStyle = x1 },
      _3656: (x0,x1) => { x0.lineWidth = x1 },
      _3658: (x0,x1) => { x0.lineCap = x1 },
      _3666: (x0,x1) => { x0.font = x1 },
      _3668: (x0,x1) => { x0.textAlign = x1 },
      _3670: (x0,x1) => { x0.textBaseline = x1 },
      _3686: x0 => x0.width,
      _3974: (x0,x1) => { x0.dropEffect = x1 },
      _3976: (x0,x1) => { x0.effectAllowed = x1 },
      _3991: x0 => x0.dataTransfer,
      _3995: () => globalThis.window,
      _4032: x0 => x0.location,
      _4033: x0 => x0.history,
      _4057: x0 => x0.innerWidth,
      _4058: x0 => x0.innerHeight,
      _4060: x0 => x0.scrollY,
      _4067: x0 => x0.devicePixelRatio,
      _4310: x0 => x0.performance,
      _4314: x0 => x0.sessionStorage,
      _4315: x0 => x0.localStorage,
      _4323: (x0,x1) => { x0.href = x1 },
      _4329: x0 => x0.hostname,
      _4333: x0 => x0.pathname,
      _4335: x0 => x0.search,
      _4337: x0 => x0.hash,
      _4489: x0 => x0.data,
      _4536: (x0,x1) => { x0.onmessage = x1 },
      _4861: x0 => x0.readyState,
      _4870: x0 => x0.protocol,
      _4874: (x0,x1) => { x0.binaryType = x1 },
      _4877: x0 => x0.code,
      _4878: x0 => x0.reason,
      _6510: x0 => x0.type,
      _6511: x0 => x0.target,
      _6559: x0 => x0.length,
      _6561: x0 => x0.length,
      _6565: (x0,x1) => { x0.childList = x1 },
      _6571: (x0,x1) => { x0.subtree = x1 },
      _6596: x0 => x0.nodeType,
      _6599: x0 => x0.isConnected,
      _6600: x0 => x0.ownerDocument,
      _6601: x0 => x0.parentNode,
      _6602: x0 => x0.parentElement,
      _6603: x0 => x0.childNodes,
      _6604: x0 => x0.firstChild,
      _6605: x0 => x0.lastChild,
      _6607: x0 => x0.nextSibling,
      _6608: x0 => x0.nodeValue,
      _6610: x0 => x0.textContent,
      _6611: (x0,x1) => { x0.textContent = x1 },
      _6615: () => globalThis.document,
      _6672: x0 => x0.documentElement,
      _6688: x0 => x0.readyState,
      _6690: (x0,x1) => { x0.title = x1 },
      _6693: x0 => x0.body,
      _6706: x0 => x0.hidden,
      _6736: x0 => x0.activeElement,
      _7015: x0 => x0.tagName,
      _7017: (x0,x1) => { x0.id = x1 },
      _7018: x0 => x0.className,
      _7019: (x0,x1) => { x0.className = x1 },
      _7020: x0 => x0.classList,
      _7023: x0 => x0.attributes,
      _7026: x0 => x0.scrollTop,
      _7027: (x0,x1) => { x0.scrollTop = x1 },
      _7031: x0 => x0.scrollHeight,
      _7034: x0 => x0.clientWidth,
      _7035: x0 => x0.clientHeight,
      _7040: x0 => x0.innerHTML,
      _7041: (x0,x1) => { x0.innerHTML = x1 },
      _7044: x0 => x0.children,
      _7045: x0 => x0.firstElementChild,
      _7046: x0 => x0.lastElementChild,
      _7047: x0 => x0.childElementCount,
      _7048: x0 => x0.previousElementSibling,
      _7049: x0 => x0.nextElementSibling,
      _7150: x0 => x0.length,
      _7154: x0 => x0.name,
      _7155: x0 => x0.value,
      _7168: x0 => x0.data,
      _7169: (x0,x1) => { x0.data = x1 },
      _7345: x0 => x0.clientX,
      _7346: x0 => x0.clientY,
      _7412: x0 => x0.deltaY,
      _7444: x0 => x0.key,
      _7445: x0 => x0.code,
      _7449: x0 => x0.altKey,
      _7520: x0 => x0.clientX,
      _7521: x0 => x0.clientY,
      _7531: x0 => x0.length,
      _7540: x0 => x0.touches,
      _7579: x0 => x0.pointerId,
      _7804: x0 => x0.style,
      _8555: x0 => x0.length,
      _9062: x0 => x0.ok,
      _11075: (x0,x1) => { x0.cssText = x1 },
      _11083: (x0,x1) => { x0.alignItems = x1 },
      _11131: (x0,x1) => { x0.background = x1 },
      _11139: (x0,x1) => { x0.backgroundColor = x1 },
      _11141: (x0,x1) => { x0.backgroundImage = x1 },
      _11381: (x0,x1) => { x0.color = x1 },
      _11453: (x0,x1) => { x0.cursor = x1 },
      _11462: x0 => x0.display,
      _11463: (x0,x1) => { x0.display = x1 },
      _11495: (x0,x1) => { x0.flex = x1 },
      _11499: (x0,x1) => { x0.flexDirection = x1 },
      _11527: (x0,x1) => { x0.fontFamily = x1 },
      _11539: (x0,x1) => { x0.fontSize = x1 },
      _11585: (x0,x1) => { x0.gap = x1 },
      _11621: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _11626: x0 => x0.height,
      _11627: (x0,x1) => { x0.height = x1 },
      _11659: (x0,x1) => { x0.inset = x1 },
      _11677: (x0,x1) => { x0.justifyContent = x1 },
      _11683: (x0,x1) => { x0.left = x1 },
      _11695: (x0,x1) => { x0.lineHeight = x1 },
      _11713: (x0,x1) => { x0.margin = x1 },
      _11735: (x0,x1) => { x0.marginTop = x1 },
      _11803: (x0,x1) => { x0.minHeight = x1 },
      _11821: (x0,x1) => { x0.objectFit = x1 },
      _11845: (x0,x1) => { x0.outline = x1 },
      _11855: (x0,x1) => { x0.overflow = x1 },
      _11889: (x0,x1) => { x0.overflowY = x1 },
      _11903: (x0,x1) => { x0.padding = x1 },
      _11911: (x0,x1) => { x0.paddingBottom = x1 },
      _11923: (x0,x1) => { x0.paddingTop = x1 },
      _11953: (x0,x1) => { x0.position = x1 },
      _12163: (x0,x1) => { x0.textAlign = x1 },
      _12179: (x0,x1) => { x0.textDecoration = x1 },
      _12245: (x0,x1) => { x0.top = x1 },
      _12249: (x0,x1) => { x0.transform = x1 },
      _12253: (x0,x1) => { x0.transformOrigin = x1 },
      _12257: (x0,x1) => { x0.transition = x1 },
      _12273: (x0,x1) => { x0.userSelect = x1 },
      _12309: (x0,x1) => { x0.whiteSpace = x1 },
      _12316: x0 => x0.width,
      _12317: (x0,x1) => { x0.width = x1 },
      _12344: x0 => x0.zIndex,
      _12345: (x0,x1) => { x0.zIndex = x1 },
      _12685: x0 => x0.name,
      _13020: x0 => x0.top,
      _13023: x0 => x0.left,
      _13030: x0 => x0.width,
      _13032: x0 => x0.height,
      _13403: () => globalThis.console,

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
