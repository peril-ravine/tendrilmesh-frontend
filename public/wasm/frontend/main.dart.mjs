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
      _1605: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _1606: (x0,x1) => x0.querySelector(x1),
      _1607: (x0,x1) => x0.getElementById(x1),
      _1608: (x0,x1,x2) => x0.setProperty(x1,x2),
      _1609: (x0,x1,x2) => x0.insertBefore(x1,x2),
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
      _1681: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1681(f,arguments.length,x0) }),
      _1682: x0 => ({detail: x0}),
      _1683: (x0,x1) => new CustomEvent(x0,x1),
      _1684: (x0,x1) => x0.item(x1),
      _1685: (x0,x1) => x0.removeAttribute(x1),
      _1686: (x0,x1) => x0.removeChild(x1),
      _1687: x0 => new BroadcastChannel(x0),
      _1688: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1688(f,arguments.length,x0) }),
      _1689: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1689(f,arguments.length,x0) }),
      _1690: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1690(f,arguments.length,x0) }),
      _1691: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1691(f,arguments.length,x0) }),
      _1692: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1692(f,arguments.length,x0) }),
      _1693: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1693(f,arguments.length,x0) }),
      _1694: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1694(f,arguments.length,x0) }),
      _1695: (x0,x1) => x0.replaceWith(x1),
      _1696: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1696(f,arguments.length,x0) }),
      _1697: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1697(f,arguments.length,x0) }),
      _1698: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1698(f,arguments.length,x0) }),
      _1699: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1699(f,arguments.length,x0) }),
      _1700: x0 => x0.hasChildNodes(),
      _1701: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1701(f,arguments.length,x0) }),
      _1702: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1702(f,arguments.length,x0) }),
      _1703: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1703(f,arguments.length,x0) }),
      _1704: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1704(f,arguments.length,x0) }),
      _1705: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1705(f,arguments.length,x0) }),
      _1706: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1706(f,arguments.length,x0) }),
      _1707: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1707(f,arguments.length,x0) }),
      _1708: (x0,x1) => x0.requestAnimationFrame(x1),
      _1709: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1709(f,arguments.length,x0) }),
      _1710: (x0,x1) => x0.cancelAnimationFrame(x1),
      _1711: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1711(f,arguments.length,x0) }),
      _1712: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1712(f,arguments.length,x0) }),
      _1713: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1713(f,arguments.length,x0) }),
      _1714: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1714(f,arguments.length,x0) }),
      _1715: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1715(f,arguments.length,x0) }),
      _1716: (x0,x1) => x0.toggle(x1),
      _1717: (x0,x1,x2,x3,x4) => x0.createLinearGradient(x1,x2,x3,x4),
      _1718: (x0,x1,x2) => x0.addColorStop(x1,x2),
      _1719: (x0,x1,x2,x3,x4,x5,x6) => x0.createRadialGradient(x1,x2,x3,x4,x5,x6),
      _1720: x0 => x0.save(),
      _1721: x0 => x0.clip(),
      _1722: x0 => x0.restore(),
      _1723: (x0,x1) => x0.measureText(x1),
      _1724: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _1725: (x0,x1,x2,x3,x4,x5,x6,x7) => x0.ellipse(x1,x2,x3,x4,x5,x6,x7),
      _1726: (x0,x1,x2,x3,x4,x5) => x0.roundRect(x1,x2,x3,x4,x5),
      _1727: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1727(f,arguments.length,x0) }),
      _1728: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1728(f,arguments.length,x0) }),
      _1729: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1729(f,arguments.length,x0) }),
      _1730: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1730(f,arguments.length,x0) }),
      _1731: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1731(f,arguments.length,x0) }),
      _1732: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1732(f,arguments.length,x0) }),
      _1733: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1733(f,arguments.length,x0) }),
      _1734: (x0,x1) => x0.contains(x1),
      _1735: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1735(f,arguments.length,x0) }),
      _1736: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1736(f,arguments.length,x0) }),
      _1737: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1737(f,arguments.length,x0) }),
      _1738: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1738(f,arguments.length,x0) }),
      _1739: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1739(f,arguments.length,x0) }),
      _1740: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1740(f,arguments.length,x0) }),
      _1741: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1741(f,arguments.length,x0) }),
      _1742: x0 => x0.now(),
      _1743: (x0,x1,x2,x3,x4,x5,x6) => x0.setTransform(x1,x2,x3,x4,x5,x6),
      _1744: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1744(f,arguments.length,x0) }),
      _1745: (x0,x1) => x0.postMessage(x1),
      _1746: x0 => x0.close(),
      _1747: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1747(f,arguments.length,x0) }),
      _1748: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1748(f,arguments.length,x0) }),
      _1749: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1749(f,arguments.length,x0) }),
      _1750: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1750(f,arguments.length,x0) }),
      _1751: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1751(f,arguments.length,x0) }),
      _1752: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1752(f,arguments.length,x0) }),
      _1753: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1753(f,arguments.length,x0) }),
      _1754: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1754(f,arguments.length,x0) }),
      _1755: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1755(f,arguments.length,x0) }),
      _1756: (x0,x1) => x0.alert(x1),
      _1757: x0 => x0.reload(),
      _1758: (x0,x1) => x0.removeItem(x1),
      _1759: x0 => x0.print(),
      _1760: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1760(f,arguments.length,x0) }),
      _1761: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      _1762: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1762(f,arguments.length,x0) }),
      _1763: (x0,x1) => x0.setPointerCapture(x1),
      _1764: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1764(f,arguments.length,x0) }),
      _1765: (x0,x1) => x0.hasPointerCapture(x1),
      _1766: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1766(f,arguments.length,x0) }),
      _1767: (x0,x1) => x0.setLineDash(x1),
      _1768: (x0,x1,x2) => x0.translate(x1,x2),
      _1769: (x0,x1) => x0.rotate(x1),
      _1770: (x0,x1,x2,x3,x4,x5,x6) => x0.bezierCurveTo(x1,x2,x3,x4,x5,x6),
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
      _1784: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1784(f,arguments.length,x0) }),
      _1785: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1785(f,arguments.length,x0) }),
      _1786: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1786(f,arguments.length,x0) }),
      _1787: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1787(f,arguments.length,x0) }),
      _1788: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1788(f,arguments.length,x0) }),
      _1789: x0 => x0.stopPropagation(),
      _1790: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1790(f,arguments.length,x0) }),
      _1791: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1791(f,arguments.length,x0) }),
      _1792: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1792(f,arguments.length,x0) }),
      _1793: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1793(f,arguments.length,x0) }),
      _1794: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1794(f,arguments.length,x0) }),
      _1795: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1795(f,arguments.length,x0) }),
      _1796: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1796(f,arguments.length,x0) }),
      _1797: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1797(f,arguments.length,x0) }),
      _1798: () => new XMLHttpRequest(),
      _1801: (x0,x1,x2) => x0.setRequestHeader(x1,x2),
      _1802: (x0,x1) => x0.send(x1),
      _1803: x0 => x0.send(),
      _1805: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1805(f,arguments.length,x0) }),
      _1806: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1806(f,arguments.length,x0) }),
      _1807: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      _1811: (x0,x1) => new WebSocket(x0,x1),
      _1812: (x0,x1) => x0.send(x1),
      _1813: (x0,x1,x2) => x0.close(x1,x2),
      _1815: x0 => x0.close(),
      _1816: x0 => x0.disconnect(),
      _1817: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._1817(f,arguments.length,x0,x1) }),
      _1818: x0 => new MutationObserver(x0),
      _1819: () => ({}),
      _1820: (x0,x1,x2) => x0.observe(x1,x2),
      _1821: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1821(f,arguments.length,x0) }),
      _1822: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1822(f,arguments.length,x0) }),
      _1823: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1823(f,arguments.length,x0) }),
      _1824: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1824(f,arguments.length,x0) }),
      _1825: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1825(f,arguments.length,x0) }),
      _1826: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1826(f,arguments.length,x0) }),
      _1827: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1827(f,arguments.length,x0) }),
      _1828: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1828(f,arguments.length,x0) }),
      _1829: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1829(f,arguments.length,x0) }),
      _1830: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1830(f,arguments.length,x0) }),
      _1831: (x0,x1) => x0.item(x1),
      _1832: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1832(f,arguments.length,x0) }),
      _1833: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1833(f,arguments.length,x0) }),
      _1834: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1834(f,arguments.length,x0) }),
      _1835: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1835(f,arguments.length,x0) }),
      _1836: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1836(f,arguments.length,x0) }),
      _1837: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1837(f,arguments.length,x0) }),
      _1838: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1838(f,arguments.length,x0) }),
      _1839: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1839(f,arguments.length,x0) }),
      _1840: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1840(f,arguments.length,x0) }),
      _1841: x0 => x0.load(),
      _1842: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1842(f,arguments.length,x0) }),
      _1843: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1843(f,arguments.length,x0) }),
      _1844: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1844(f,arguments.length,x0) }),
      _1845: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1845(f,arguments.length,x0) }),
      _1846: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1846(f,arguments.length,x0) }),
      _1847: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1847(f,arguments.length,x0) }),
      _1848: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1848(f,arguments.length,x0) }),
      _1849: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1849(f,arguments.length,x0) }),
      _1850: (x0,x1,x2) => x0.scale(x1,x2),
      _1851: (x0,x1) => x0.getComputedStyle(x1),
      _1852: (x0,x1) => x0.getPropertyValue(x1),
      _1853: x0 => x0.play(),
      _1854: x0 => x0.pause(),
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
      _1874: (module,f) => finalizeWrapper(f, function() { return module.exports._1874(f,arguments.length) }),
      _1875: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _1876: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1876(f,arguments.length,x0) }),
      _1877: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1877(f,arguments.length,x0) }),
      _1878: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1878(f,arguments.length,x0) }),
      _1879: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1879(f,arguments.length,x0) }),
      _1880: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1880(f,arguments.length,x0) }),
      _1881: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1881(f,arguments.length,x0) }),
      _1882: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1882(f,arguments.length,x0) }),
      _1883: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1883(f,arguments.length,x0) }),
      _1884: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1884(f,arguments.length,x0) }),
      _1885: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1885(f,arguments.length,x0) }),
      _1886: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1886(f,arguments.length,x0) }),
      _1887: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1887(f,arguments.length,x0) }),
      _1888: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1888(f,arguments.length,x0) }),
      _1892: (x0,x1) => x0.error(x1),
      _1893: (x0,x1) => x0.enable(x1),
      _1894: (x0,x1,x2) => x0.blendFunc(x1,x2),
      _1895: (x0,x1,x2) => x0.getUniformLocation(x1,x2),
      _1896: x0 => x0.createBuffer(),
      _1897: (x0,x1,x2) => x0.bindBuffer(x1,x2),
      _1898: (x0,x1,x2,x3) => x0.bufferData(x1,x2,x3),
      _1899: (x0,x1,x2,x3,x4) => x0.viewport(x1,x2,x3,x4),
      _1900: (x0,x1,x2,x3,x4) => x0.clearColor(x1,x2,x3,x4),
      _1901: (x0,x1) => x0.clear(x1),
      _1902: x0 => x0.createTexture(),
      _1903: (x0,x1,x2) => x0.bindTexture(x1,x2),
      _1904: (x0,x1,x2,x3,x4,x5,x6) => x0.texImage2D(x1,x2,x3,x4,x5,x6),
      _1905: (x0,x1,x2,x3) => x0.texParameteri(x1,x2,x3),
      _1906: (x0,x1) => x0.useProgram(x1),
      _1907: (x0,x1,x2,x3) => x0.uniformMatrix4fv(x1,x2,x3),
      _1908: (x0,x1) => x0.activeTexture(x1),
      _1909: (x0,x1,x2) => x0.uniform1i(x1,x2),
      _1910: (x0,x1,x2,x3,x4,x5) => x0.uniform4f(x1,x2,x3,x4,x5),
      _1911: (x0,x1) => x0.enableVertexAttribArray(x1),
      _1912: (x0,x1,x2,x3,x4,x5,x6) => x0.vertexAttribPointer(x1,x2,x3,x4,x5,x6),
      _1913: (x0,x1,x2,x3) => x0.drawArrays(x1,x2,x3),
      _1914: x0 => x0.createProgram(),
      _1915: (x0,x1,x2) => x0.attachShader(x1,x2),
      _1916: (x0,x1) => x0.linkProgram(x1),
      _1917: (x0,x1,x2) => x0.getProgramParameter(x1,x2),
      _1918: (x0,x1) => x0.getProgramInfoLog(x1),
      _1919: (x0,x1) => x0.createShader(x1),
      _1920: (x0,x1,x2) => x0.shaderSource(x1,x2),
      _1921: (x0,x1) => x0.compileShader(x1),
      _1922: (x0,x1,x2) => x0.getShaderParameter(x1,x2),
      _1923: (x0,x1) => x0.getShaderInfoLog(x1),
      _1924: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.texImage2D(x1,x2,x3,x4,x5,x6,x7,x8,x9),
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
      _1940: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1940(f,arguments.length,x0) }),
      _1941: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1941(f,arguments.length,x0) }),
      _1942: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1942(f,arguments.length,x0) }),
      _1946: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1946(f,arguments.length,x0) }),
      _1947: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1947(f,arguments.length,x0) }),
      _1948: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1948(f,arguments.length,x0) }),
      _1949: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1949(f,arguments.length,x0) }),
      _1953: (x0,x1,x2) => x0.open(x1,x2),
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
      _1994: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1994(f,arguments.length,x0) }),
      _1995: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1995(f,arguments.length,x0) }),
      _1996: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1996(f,arguments.length,x0) }),
      _1997: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1997(f,arguments.length,x0) }),
      _1998: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1998(f,arguments.length,x0) }),
      _1999: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._1999(f,arguments.length,x0) }),
      _2000: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2000(f,arguments.length,x0) }),
      _2001: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2001(f,arguments.length,x0) }),
      _2002: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2002(f,arguments.length,x0) }),
      _2003: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2003(f,arguments.length,x0) }),
      _2004: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2004(f,arguments.length,x0) }),
      _2005: (x0,x1,x2) => x0.createElementNS(x1,x2),
      _2006: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2006(f,arguments.length,x0) }),
      _2007: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2007(f,arguments.length,x0) }),
      _2008: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2008(f,arguments.length,x0) }),
      _2009: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2009(f,arguments.length,x0) }),
      _2010: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2010(f,arguments.length,x0) }),
      _2011: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2011(f,arguments.length,x0) }),
      _2012: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2012(f,arguments.length,x0) }),
      _2013: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2013(f,arguments.length,x0) }),
      _2014: (x0,x1) => x0.namedItem(x1),
      _2015: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2015(f,arguments.length,x0) }),
      _2016: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2016(f,arguments.length,x0) }),
      _2017: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2017(f,arguments.length,x0) }),
      _2018: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2018(f,arguments.length,x0) }),
      _2019: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2019(f,arguments.length,x0) }),
      _2020: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2020(f,arguments.length,x0) }),
      _2021: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2021(f,arguments.length,x0) }),
      _2022: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2022(f,arguments.length,x0) }),
      _2023: (x0,x1) => x0.removeProperty(x1),
      _2024: x0 => x0.scrollIntoView(),
      _2025: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2025(f,arguments.length,x0) }),
      _2026: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2026(f,arguments.length,x0) }),
      _2027: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2027(f,arguments.length,x0) }),
      _2028: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2028(f,arguments.length,x0) }),
      _2029: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2029(f,arguments.length,x0) }),
      _2030: x0 => ({once: x0}),
      _2031: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2031(f,arguments.length,x0) }),
      _2032: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2032(f,arguments.length,x0) }),
      _2033: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2033(f,arguments.length,x0) }),
      _2034: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2034(f,arguments.length,x0) }),
      _2035: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2035(f,arguments.length,x0) }),
      _2036: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2036(f,arguments.length,x0) }),
      _2037: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2037(f,arguments.length,x0) }),
      _2038: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _2039: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2039(f,arguments.length,x0) }),
      _2040: (x0,x1) => x0.querySelectorAll(x1),
      _2041: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2041(f,arguments.length,x0) }),
      _2042: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2042(f,arguments.length,x0) }),
      _2043: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2043(f,arguments.length,x0) }),
      _2044: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _2046: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2046(f,arguments.length,x0) }),
      _2047: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2047(f,arguments.length,x0) }),
      _2048: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2048(f,arguments.length,x0) }),
      _2049: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2049(f,arguments.length,x0) }),
      _2050: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2050(f,arguments.length,x0) }),
      _2058: x0 => new CustomEvent(x0),
      _2059: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2059(f,arguments.length,x0) }),
      _2060: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2060(f,arguments.length,x0) }),
      _2061: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2061(f,arguments.length,x0) }),
      _2062: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2062(f,arguments.length,x0) }),
      _2063: (x0,x1) => x0.querySelectorAll(x1),
      _2064: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2064(f,arguments.length,x0) }),
      _2065: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2065(f,arguments.length,x0) }),
      _2066: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2066(f,arguments.length,x0) }),
      _2067: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2067(f,arguments.length,x0) }),
      _2072: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2072(f,arguments.length,x0) }),
      _2073: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2073(f,arguments.length,x0) }),
      _2074: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2074(f,arguments.length,x0) }),
      _2075: () => new FormData(),
      _2076: (x0,x1,x2) => x0.append(x1,x2),
      _2077: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2077(f,arguments.length,x0) }),
      _2078: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2078(f,arguments.length,x0) }),
      _2079: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._2079(f,arguments.length,x0) }),
      _2084: o => o instanceof Array,
      _2087: (a, l) => a.length = l,
      _2089: (a, i) => a.splice(i, 1),
      _2090: (a, s) => a.join(s),
      _2093: (a, b) => a == b ? 0 : (a > b ? 1 : -1),
      _2094: a => a.length,
      _2095: (a, l) => a.length = l,
      _2096: (a, i) => a[i],
      _2097: (a, i, v) => a[i] = v,
      _2099: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _2102: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _2103: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _2104: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _2105: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _2106: o => o instanceof Uint8ClampedArray,
      _2107: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _2108: o => o instanceof Uint16Array,
      _2109: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _2110: o => o instanceof Int16Array,
      _2111: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _2112: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _2113: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _2114: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _2115: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _2118: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _2119: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _2120: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _2121: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _2122: (a, i) => a.push(i),
      _2123: (t, s) => t.set(s),
      _2125: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _2127: o => o.buffer,
      _2128: o => o.byteOffset,
      _2129: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _2130: (b, o) => new DataView(b, o),
      _2131: (b, o, l) => new DataView(b, o, l),
      _2132: Function.prototype.call.bind(DataView.prototype.getUint8),
      _2133: Function.prototype.call.bind(DataView.prototype.setUint8),
      _2134: Function.prototype.call.bind(DataView.prototype.getInt8),
      _2135: Function.prototype.call.bind(DataView.prototype.setInt8),
      _2136: Function.prototype.call.bind(DataView.prototype.getUint16),
      _2137: Function.prototype.call.bind(DataView.prototype.setUint16),
      _2138: Function.prototype.call.bind(DataView.prototype.getInt16),
      _2139: Function.prototype.call.bind(DataView.prototype.setInt16),
      _2140: Function.prototype.call.bind(DataView.prototype.getUint32),
      _2141: Function.prototype.call.bind(DataView.prototype.setUint32),
      _2142: Function.prototype.call.bind(DataView.prototype.getInt32),
      _2143: Function.prototype.call.bind(DataView.prototype.setInt32),
      _2148: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _2149: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _2150: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _2151: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _2152: Function.prototype.call.bind(Number.prototype.toString),
      _2153: Function.prototype.call.bind(BigInt.prototype.toString),
      _2154: Function.prototype.call.bind(Number.prototype.toString),
      _2155: (d, digits) => d.toFixed(digits),
      _2158: (d, precision) => d.toPrecision(precision),
      _2228: (x0,x1) => { x0.onerror = x1 },
      _2230: (x0,x1) => { x0.onload = x1 },
      _2232: (x0,x1) => { x0.ontimeout = x1 },
      _2242: (x0,x1) => { x0.timeout = x1 },
      _2247: x0 => x0.status,
      _2252: x0 => x0.responseText,
      _2281: x0 => x0.length,
      _2295: (x0,x1) => { x0.title = x1 },
      _2303: (x0,x1) => { x0.hidden = x1 },
      _2316: (x0,x1) => { x0.innerText = x1 },
      _2324: x0 => x0.offsetWidth,
      _2325: x0 => x0.offsetHeight,
      _2326: x0 => x0.style,
      _2467: (x0,x1) => { x0.onwheel = x1 },
      _2489: (x0,x1) => { x0.onpointerdown = x1 },
      _2491: (x0,x1) => { x0.onpointermove = x1 },
      _2523: x0 => x0.dataset,
      _2529: (x0,x1) => { x0.tabIndex = x1 },
      _2531: (x0,x1,x2) => { x0[x1] = x2 },
      _2579: x0 => x0.content,
      _2683: (x0,x1) => { x0.target = x1 },
      _2685: (x0,x1) => { x0.download = x1 },
      _2689: (x0,x1) => { x0.rel = x1 },
      _2710: (x0,x1) => { x0.href = x1 },
      _2741: (x0,x1) => { x0.src = x1 },
      _2755: (x0,x1) => { x0.alt = x1 },
      _2757: (x0,x1) => { x0.src = x1 },
      _2781: (x0,x1) => { x0.loading = x1 },
      _2802: (x0,x1) => { x0.src = x1 },
      _2809: (x0,x1) => { x0.allow = x1 },
      _2930: (x0,x1) => { x0.src = x1 },
      _2938: (x0,x1) => { x0.preload = x1 },
      _2942: x0 => x0.currentTime,
      _2943: (x0,x1) => { x0.currentTime = x1 },
      _2944: x0 => x0.duration,
      _2945: x0 => x0.paused,
      _2956: (x0,x1) => { x0.autoplay = x1 },
      _2960: (x0,x1) => { x0.controls = x1 },
      _2964: (x0,x1) => { x0.muted = x1 },
      _3234: x0 => x0.elements,
      _3238: (x0,x1) => { x0.htmlFor = x1 },
      _3254: (x0,x1) => { x0.autocomplete = x1 },
      _3257: x0 => x0.checked,
      _3258: (x0,x1) => { x0.checked = x1 },
      _3262: (x0,x1) => { x0.disabled = x1 },
      _3264: x0 => x0.files,
      _3282: (x0,x1) => { x0.max = x1 },
      _3284: (x0,x1) => { x0.maxLength = x1 },
      _3286: (x0,x1) => { x0.min = x1 },
      _3291: x0 => x0.name,
      _3292: (x0,x1) => { x0.name = x1 },
      _3296: (x0,x1) => { x0.placeholder = x1 },
      _3297: x0 => x0.readOnly,
      _3298: (x0,x1) => { x0.readOnly = x1 },
      _3300: (x0,x1) => { x0.required = x1 },
      _3306: (x0,x1) => { x0.step = x1 },
      _3307: x0 => x0.type,
      _3308: (x0,x1) => { x0.type = x1 },
      _3311: x0 => x0.value,
      _3312: (x0,x1) => { x0.value = x1 },
      _3323: x0 => x0.selectionStart,
      _3346: (x0,x1) => { x0.disabled = x1 },
      _3361: (x0,x1) => { x0.type = x1 },
      _3395: x0 => x0.options,
      _3399: x0 => x0.selectedIndex,
      _3400: (x0,x1) => { x0.selectedIndex = x1 },
      _3401: x0 => x0.value,
      _3402: (x0,x1) => { x0.value = x1 },
      _3420: (x0,x1) => { x0.selected = x1 },
      _3421: x0 => x0.value,
      _3422: (x0,x1) => { x0.value = x1 },
      _3424: (x0,x1) => { x0.text = x1 },
      _3442: (x0,x1) => { x0.maxLength = x1 },
      _3445: x0 => x0.name,
      _3446: (x0,x1) => { x0.name = x1 },
      _3448: (x0,x1) => { x0.placeholder = x1 },
      _3452: (x0,x1) => { x0.required = x1 },
      _3454: (x0,x1) => { x0.rows = x1 },
      _3460: x0 => x0.value,
      _3461: (x0,x1) => { x0.value = x1 },
      _3547: x0 => x0.open,
      _3583: x0 => x0.content,
      _3603: x0 => x0.width,
      _3604: (x0,x1) => { x0.width = x1 },
      _3605: x0 => x0.height,
      _3606: (x0,x1) => { x0.height = x1 },
      _3643: (x0,x1) => { x0.globalAlpha = x1 },
      _3651: (x0,x1) => { x0.strokeStyle = x1 },
      _3653: (x0,x1) => { x0.fillStyle = x1 },
      _3665: (x0,x1) => { x0.lineWidth = x1 },
      _3667: (x0,x1) => { x0.lineCap = x1 },
      _3675: (x0,x1) => { x0.font = x1 },
      _3677: (x0,x1) => { x0.textAlign = x1 },
      _3679: (x0,x1) => { x0.textBaseline = x1 },
      _3695: x0 => x0.width,
      _3983: (x0,x1) => { x0.dropEffect = x1 },
      _3985: (x0,x1) => { x0.effectAllowed = x1 },
      _4000: x0 => x0.dataTransfer,
      _4004: () => globalThis.window,
      _4038: x0 => x0.document,
      _4041: x0 => x0.location,
      _4042: x0 => x0.history,
      _4067: x0 => x0.innerHeight,
      _4069: x0 => x0.scrollY,
      _4076: x0 => x0.devicePixelRatio,
      _4319: x0 => x0.performance,
      _4323: x0 => x0.sessionStorage,
      _4324: x0 => x0.localStorage,
      _4331: x0 => x0.href,
      _4332: (x0,x1) => { x0.href = x1 },
      _4338: x0 => x0.hostname,
      _4342: x0 => x0.pathname,
      _4344: x0 => x0.search,
      _4346: x0 => x0.hash,
      _4498: x0 => x0.data,
      _4545: (x0,x1) => { x0.onmessage = x1 },
      _4870: x0 => x0.readyState,
      _4879: x0 => x0.protocol,
      _4883: (x0,x1) => { x0.binaryType = x1 },
      _4886: x0 => x0.code,
      _4887: x0 => x0.reason,
      _6519: x0 => x0.type,
      _6520: x0 => x0.target,
      _6568: x0 => x0.length,
      _6570: x0 => x0.length,
      _6574: (x0,x1) => { x0.childList = x1 },
      _6580: (x0,x1) => { x0.subtree = x1 },
      _6605: x0 => x0.nodeType,
      _6608: x0 => x0.isConnected,
      _6609: x0 => x0.ownerDocument,
      _6610: x0 => x0.parentNode,
      _6611: x0 => x0.parentElement,
      _6612: x0 => x0.childNodes,
      _6613: x0 => x0.firstChild,
      _6614: x0 => x0.lastChild,
      _6616: x0 => x0.nextSibling,
      _6617: x0 => x0.nodeValue,
      _6619: x0 => x0.textContent,
      _6620: (x0,x1) => { x0.textContent = x1 },
      _6624: () => globalThis.document,
      _6681: x0 => x0.documentElement,
      _6683: x0 => x0.scrollingElement,
      _6693: x0 => x0.referrer,
      _6697: x0 => x0.readyState,
      _6699: (x0,x1) => { x0.title = x1 },
      _6702: x0 => x0.body,
      _6704: x0 => x0.head,
      _6715: x0 => x0.hidden,
      _6745: x0 => x0.activeElement,
      _7024: x0 => x0.tagName,
      _7026: (x0,x1) => { x0.id = x1 },
      _7027: x0 => x0.className,
      _7028: (x0,x1) => { x0.className = x1 },
      _7029: x0 => x0.classList,
      _7032: x0 => x0.attributes,
      _7035: x0 => x0.scrollTop,
      _7036: (x0,x1) => { x0.scrollTop = x1 },
      _7040: x0 => x0.scrollHeight,
      _7043: x0 => x0.clientWidth,
      _7044: x0 => x0.clientHeight,
      _7049: x0 => x0.innerHTML,
      _7050: (x0,x1) => { x0.innerHTML = x1 },
      _7053: x0 => x0.children,
      _7054: x0 => x0.firstElementChild,
      _7055: x0 => x0.lastElementChild,
      _7056: x0 => x0.childElementCount,
      _7057: x0 => x0.previousElementSibling,
      _7058: x0 => x0.nextElementSibling,
      _7159: x0 => x0.length,
      _7163: x0 => x0.name,
      _7164: x0 => x0.value,
      _7177: x0 => x0.data,
      _7178: (x0,x1) => { x0.data = x1 },
      _7354: x0 => x0.clientX,
      _7355: x0 => x0.clientY,
      _7421: x0 => x0.deltaY,
      _7453: x0 => x0.key,
      _7454: x0 => x0.code,
      _7458: x0 => x0.altKey,
      _7529: x0 => x0.clientX,
      _7530: x0 => x0.clientY,
      _7540: x0 => x0.length,
      _7549: x0 => x0.touches,
      _7588: x0 => x0.pointerId,
      _7813: x0 => x0.style,
      _8564: x0 => x0.length,
      _9071: x0 => x0.ok,
      _11084: (x0,x1) => { x0.cssText = x1 },
      _11092: (x0,x1) => { x0.alignItems = x1 },
      _11140: (x0,x1) => { x0.background = x1 },
      _11148: (x0,x1) => { x0.backgroundColor = x1 },
      _11150: (x0,x1) => { x0.backgroundImage = x1 },
      _11194: (x0,x1) => { x0.border = x1 },
      _11310: (x0,x1) => { x0.borderRadius = x1 },
      _11390: (x0,x1) => { x0.color = x1 },
      _11462: (x0,x1) => { x0.cursor = x1 },
      _11471: x0 => x0.display,
      _11472: (x0,x1) => { x0.display = x1 },
      _11504: (x0,x1) => { x0.flex = x1 },
      _11508: (x0,x1) => { x0.flexDirection = x1 },
      _11536: (x0,x1) => { x0.fontFamily = x1 },
      _11548: (x0,x1) => { x0.fontSize = x1 },
      _11584: (x0,x1) => { x0.fontWeight = x1 },
      _11594: (x0,x1) => { x0.gap = x1 },
      _11630: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _11635: x0 => x0.height,
      _11636: (x0,x1) => { x0.height = x1 },
      _11668: (x0,x1) => { x0.inset = x1 },
      _11686: (x0,x1) => { x0.justifyContent = x1 },
      _11692: (x0,x1) => { x0.left = x1 },
      _11704: (x0,x1) => { x0.lineHeight = x1 },
      _11722: (x0,x1) => { x0.margin = x1 },
      _11730: (x0,x1) => { x0.marginBottom = x1 },
      _11742: (x0,x1) => { x0.marginRight = x1 },
      _11744: (x0,x1) => { x0.marginTop = x1 },
      _11808: (x0,x1) => { x0.maxWidth = x1 },
      _11812: (x0,x1) => { x0.minHeight = x1 },
      _11830: (x0,x1) => { x0.objectFit = x1 },
      _11854: (x0,x1) => { x0.outline = x1 },
      _11864: (x0,x1) => { x0.overflow = x1 },
      _11898: (x0,x1) => { x0.overflowY = x1 },
      _11912: (x0,x1) => { x0.padding = x1 },
      _11920: (x0,x1) => { x0.paddingBottom = x1 },
      _11932: (x0,x1) => { x0.paddingTop = x1 },
      _11962: (x0,x1) => { x0.position = x1 },
      _12172: (x0,x1) => { x0.textAlign = x1 },
      _12188: (x0,x1) => { x0.textDecoration = x1 },
      _12254: (x0,x1) => { x0.top = x1 },
      _12258: (x0,x1) => { x0.transform = x1 },
      _12262: (x0,x1) => { x0.transformOrigin = x1 },
      _12266: (x0,x1) => { x0.transition = x1 },
      _12282: (x0,x1) => { x0.userSelect = x1 },
      _12318: (x0,x1) => { x0.whiteSpace = x1 },
      _12325: x0 => x0.width,
      _12326: (x0,x1) => { x0.width = x1 },
      _12353: x0 => x0.zIndex,
      _12354: (x0,x1) => { x0.zIndex = x1 },
      _12694: x0 => x0.name,
      _13029: x0 => x0.top,
      _13032: x0 => x0.left,
      _13039: x0 => x0.width,
      _13041: x0 => x0.height,
      _13412: () => globalThis.console,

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
