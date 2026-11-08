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
            _4: (s) => +s,
      _5: Date.now,
      _7: s => new Date(s * 1000).getTimezoneOffset() * 60,
      _8: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      _29: s => JSON.stringify(s),
      _30: s => printToConsole(s),
      _31: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      _32: (o, p, r) => o.replaceAll(p, () => r),
      _33: (o, p, r) => o.replace(p, () => r),
      _34: Function.prototype.call.bind(String.prototype.toLowerCase),
      _35: s => s.toUpperCase(),
      _36: s => s.trim(),
      _39: (string, times) => string.repeat(times),
      _40: Function.prototype.call.bind(String.prototype.indexOf),
      _41: (s, p, i) => s.lastIndexOf(p, i),
      _42: (string, token) => string.split(token),
      _43: Object.is,
      _47: (o, t) => typeof o === t,
      _48: (o, c) => o instanceof c,
      _49: o => Object.keys(o),
      _103: () => new Array(),
      _104: x0 => new Array(x0),
      _106: x0 => x0.length,
      _108: (x0,x1) => x0[x1],
      _109: (x0,x1,x2) => { x0[x1] = x2 },
      _113: (x0,x1,x2) => new DataView(x0,x1,x2),
      _115: x0 => new Int8Array(x0),
      _116: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      _117: x0 => new Uint8Array(x0),
      _119: x0 => new Uint8ClampedArray(x0),
      _121: x0 => new Int16Array(x0),
      _123: x0 => new Uint16Array(x0),
      _125: x0 => new Int32Array(x0),
      _127: x0 => new Uint32Array(x0),
      _129: x0 => new Float32Array(x0),
      _131: x0 => new Float64Array(x0),
      _156: x0 => x0.random(),
      _159: () => globalThis.Math,
      _172: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      _173: (handle) => clearTimeout(handle),
      _174: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      _176: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      _177: () => Date.now(),
      _178: () => new Error().stack,
      _179: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      _180: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      _181: (x0,x1) => x0.exec(x1),
      _182: (x0,x1) => x0.test(x1),
      _185: o => o === undefined,
      _187: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      _189: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      _190: o => o instanceof RegExp,
      _191: (l, r) => l === r,
      _192: o => o,
      _193: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      _194: o => o,
      _195: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      _196: o => o,
      _197: b => !!b,
      _198: o => o.length,
      _200: (o, i) => o[i],
      _201: f => f.dartFunction,
      _202: () => ({}),
      _203: () => [],
      _205: () => globalThis,
      _208: (o, p) => o[p],
      _209: (o, p, v) => o[p] = v,
      _212: o => String(o),
      _213: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      _214: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._214(f,arguments.length,x0) }),
      _215: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._215(f,arguments.length,x0,x1) }),
      _216: o => {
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
      _217: o => [o],
      _218: (o0, o1) => [o0, o1],
      _219: (o0, o1, o2) => [o0, o1, o2],
      _220: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      _221: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      _222: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      _223: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      _232: x0 => new ArrayBuffer(x0),
      _235: x0 => x0.index,
      _237: x0 => x0.flags,
      _238: x0 => x0.multiline,
      _239: x0 => x0.ignoreCase,
      _240: x0 => x0.unicode,
      _241: x0 => x0.dotAll,
      _242: (x0,x1) => { x0.lastIndex = x1 },
      _244: (o, p) => o[p],
      _247: () => new XMLHttpRequest(),
      _250: (x0,x1,x2) => x0.setRequestHeader(x1,x2),
      _251: (x0,x1) => x0.send(x1),
      _252: x0 => x0.send(),
      _253: (x0,x1) => x0.createElement(x1),
      _255: (x0,x1) => x0.querySelector(x1),
      _256: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._256(f,arguments.length,x0) }),
      _257: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._257(f,arguments.length,x0) }),
      _258: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      _259: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      _260: x0 => x0.preventDefault(),
      _262: x0 => x0.stopPropagation(),
      _265: (x0,x1) => new WebSocket(x0,x1),
      _266: (x0,x1) => x0.send(x1),
      _267: (x0,x1,x2) => x0.close(x1,x2),
      _269: x0 => x0.close(),
      _270: (x0,x1) => x0.appendChild(x1),
      _271: x0 => x0.remove(),
      _273: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _276: (x0,x1) => x0.append(x1),
      _310: (x0,x1) => x0.contains(x1),
      _311: (x0,x1) => x0.remove(x1),
      _312: (x0,x1) => x0.add(x1),
      _314: (x0,x1) => x0.getElementById(x1),
      _317: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _332: x0 => new BroadcastChannel(x0),
      _334: (x0,x1) => x0.postMessage(x1),
      _336: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._336(f,arguments.length,x0) }),
      _337: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._337(f,arguments.length,x0) }),
      _338: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._338(f,arguments.length,x0) }),
      _339: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._339(f,arguments.length,x0) }),
      _340: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._340(f,arguments.length,x0) }),
      _341: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._341(f,arguments.length,x0) }),
      _342: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._342(f,arguments.length,x0) }),
      _343: (x0,x1) => x0.alert(x1),
      _344: (x0,x1) => x0.getAttribute(x1),
      _345: (x0,x1,x2) => x0.setProperty(x1,x2),
      _346: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _347: (x0,x1) => x0.getContext(x1),
      _348: x0 => x0.save(),
      _349: x0 => x0.beginPath(),
      _350: (x0,x1,x2) => x0.moveTo(x1,x2),
      _351: (x0,x1,x2) => x0.lineTo(x1,x2),
      _352: x0 => x0.stroke(),
      _353: x0 => x0.restore(),
      _354: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _355: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._355(f,arguments.length,x0) }),
      _356: (x0,x1) => x0.requestAnimationFrame(x1),
      _357: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _358: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _359: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._359(f,arguments.length,x0) }),
      _360: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._360(f,arguments.length,x0) }),
      _361: (x0,x1,x2) => x0.translate(x1,x2),
      _362: (x0,x1) => x0.rotate(x1),
      _363: x0 => x0.fill(),
      _365: (module,f) => finalizeWrapper(f, function() { return module.exports._365(f,arguments.length) }),
      _366: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _367: (module,f) => finalizeWrapper(f, function() { return module.exports._367(f,arguments.length) }),
      _368: (x0,x1) => x0.item(x1),
      _369: x0 => x0.reset(),
      _370: x0 => x0.play(),
      _371: x0 => x0.pause(),
      _372: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._372(f,arguments.length,x0) }),
      _373: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._373(f,arguments.length,x0) }),
      _374: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._374(f,arguments.length,x0) }),
      _375: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._375(f,arguments.length,x0) }),
      _376: (x0,x1) => x0.toggle(x1),
      _377: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._377(f,arguments.length,x0) }),
      _378: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._378(f,arguments.length,x0) }),
      _379: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._379(f,arguments.length,x0) }),
      _380: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._380(f,arguments.length,x0) }),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._382(f,arguments.length,x0) }),
      _383: (x0,x1,x2) => x0.toggle(x1,x2),
      _384: x0 => x0.scrollIntoView(),
      _385: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._385(f,arguments.length,x0) }),
      _386: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._386(f,arguments.length,x0) }),
      _387: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._387(f,arguments.length,x0) }),
      _388: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._388(f,arguments.length,x0) }),
      _389: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._389(f,arguments.length,x0) }),
      _390: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._390(f,arguments.length,x0) }),
      _391: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._391(f,arguments.length,x0) }),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: x0 => x0.getBoundingClientRect(),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._395(f,arguments.length,x0) }),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
      _397: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._397(f,arguments.length,x0) }),
      _398: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._398(f,arguments.length,x0) }),
      _399: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._399(f,arguments.length,x0) }),
      _400: (x0,x1,x2) => x0.setItem(x1,x2),
      _401: (x0,x1) => x0.getItem(x1),
      _402: (x0,x1) => x0.removeItem(x1),
      _403: (x0,x1,x2) => x0.open(x1,x2),
      _404: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._404(f,arguments.length,x0) }),
      _405: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._405(f,arguments.length,x0) }),
      _413: o => o instanceof Array,
      _423: a => a.length,
      _425: (a, i) => a[i],
      _428: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _431: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _432: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _433: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _434: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _435: o => o instanceof Uint8ClampedArray,
      _436: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _437: o => o instanceof Uint16Array,
      _438: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _439: o => o instanceof Int16Array,
      _440: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _441: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _442: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _443: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _444: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _447: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _448: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _449: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _450: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _451: (a, i) => a.push(i),
      _452: (t, s) => t.set(s),
      _454: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _456: o => o.buffer,
      _457: o => o.byteOffset,
      _458: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _459: (b, o) => new DataView(b, o),
      _460: (b, o, l) => new DataView(b, o, l),
      _461: Function.prototype.call.bind(DataView.prototype.getUint8),
      _462: Function.prototype.call.bind(DataView.prototype.setUint8),
      _463: Function.prototype.call.bind(DataView.prototype.getInt8),
      _464: Function.prototype.call.bind(DataView.prototype.setInt8),
      _465: Function.prototype.call.bind(DataView.prototype.getUint16),
      _466: Function.prototype.call.bind(DataView.prototype.setUint16),
      _467: Function.prototype.call.bind(DataView.prototype.getInt16),
      _468: Function.prototype.call.bind(DataView.prototype.setInt16),
      _469: Function.prototype.call.bind(DataView.prototype.getUint32),
      _470: Function.prototype.call.bind(DataView.prototype.setUint32),
      _471: Function.prototype.call.bind(DataView.prototype.getInt32),
      _472: Function.prototype.call.bind(DataView.prototype.setInt32),
      _477: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _478: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _479: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _480: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _481: Function.prototype.call.bind(Number.prototype.toString),
      _482: Function.prototype.call.bind(BigInt.prototype.toString),
      _483: Function.prototype.call.bind(Number.prototype.toString),
      _484: (d, digits) => d.toFixed(digits),
      _522: (x0,x1) => { x0.onerror = x1 },
      _524: (x0,x1) => { x0.onload = x1 },
      _541: x0 => x0.status,
      _546: x0 => x0.responseText,
      _590: (x0,x1) => { x0.title = x1 },
      _611: (x0,x1) => { x0.innerText = x1 },
      _619: x0 => x0.offsetWidth,
      _620: x0 => x0.offsetHeight,
      _621: x0 => x0.style,
      _818: x0 => x0.dataset,
      _826: (x0,x1,x2) => { x0[x1] = x2 },
      _874: x0 => x0.content,
      _978: (x0,x1) => { x0.target = x1 },
      _1005: (x0,x1) => { x0.href = x1 },
      _1051: (x0,x1) => { x0.alt = x1 },
      _1053: (x0,x1) => { x0.src = x1 },
      _1098: (x0,x1) => { x0.src = x1 },
      _1105: (x0,x1) => { x0.allow = x1 },
      _1227: (x0,x1) => { x0.src = x1 },
      _1242: x0 => x0.paused,
      _1257: (x0,x1) => { x0.controls = x1 },
      _1531: x0 => x0.elements,
      _1535: (x0,x1) => { x0.htmlFor = x1 },
      _1554: x0 => x0.checked,
      _1555: (x0,x1) => { x0.checked = x1 },
      _1588: x0 => x0.name,
      _1589: (x0,x1) => { x0.name = x1 },
      _1593: (x0,x1) => { x0.placeholder = x1 },
      _1597: (x0,x1) => { x0.required = x1 },
      _1605: (x0,x1) => { x0.type = x1 },
      _1608: x0 => x0.value,
      _1609: (x0,x1) => { x0.value = x1 },
      _1643: (x0,x1) => { x0.disabled = x1 },
      _1658: (x0,x1) => { x0.type = x1 },
      _1742: x0 => x0.name,
      _1743: (x0,x1) => { x0.name = x1 },
      _1745: (x0,x1) => { x0.placeholder = x1 },
      _1749: (x0,x1) => { x0.required = x1 },
      _1757: x0 => x0.value,
      _1900: x0 => x0.width,
      _1901: (x0,x1) => { x0.width = x1 },
      _1902: x0 => x0.height,
      _1903: (x0,x1) => { x0.height = x1 },
      _1958: (x0,x1) => { x0.strokeStyle = x1 },
      _1960: (x0,x1) => { x0.fillStyle = x1 },
      _1972: (x0,x1) => { x0.lineWidth = x1 },
      _1974: (x0,x1) => { x0.lineCap = x1 },
      _2312: () => globalThis.window,
      _2348: x0 => x0.document,
      _2351: x0 => x0.location,
      _2634: x0 => x0.localStorage,
      _2642: x0 => x0.href,
      _2643: (x0,x1) => { x0.href = x1 },
      _2649: x0 => x0.hostname,
      _2653: x0 => x0.pathname,
      _2810: x0 => x0.data,
      _2857: (x0,x1) => { x0.onmessage = x1 },
      _3182: x0 => x0.readyState,
      _3191: x0 => x0.protocol,
      _3195: (x0,x1) => { x0.binaryType = x1 },
      _3198: x0 => x0.code,
      _3199: x0 => x0.reason,
      _4867: x0 => x0.target,
      _4918: x0 => x0.length,
      _4962: x0 => x0.parentNode,
      _4965: x0 => x0.firstChild,
      _4972: (x0,x1) => { x0.textContent = x1 },
      _4976: () => globalThis.document,
      _5036: x0 => x0.documentElement,
      _5048: x0 => x0.referrer,
      _5054: (x0,x1) => { x0.title = x1 },
      _5057: x0 => x0.body,
      _5059: x0 => x0.head,
      _5389: (x0,x1) => { x0.id = x1 },
      _5391: (x0,x1) => { x0.className = x1 },
      _5392: x0 => x0.classList,
      _5413: (x0,x1) => { x0.innerHTML = x1 },
      _5418: x0 => x0.lastElementChild,
      _9469: (x0,x1) => { x0.alignItems = x1 },
      _9515: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9517: (x0,x1) => { x0.background = x1 },
      _9525: (x0,x1) => { x0.backgroundColor = x1 },
      _9527: (x0,x1) => { x0.backgroundImage = x1 },
      _9531: (x0,x1) => { x0.backgroundPosition = x1 },
      _9543: (x0,x1) => { x0.backgroundSize = x1 },
      _9571: (x0,x1) => { x0.border = x1 },
      _9601: (x0,x1) => { x0.borderBottom = x1 },
      _9687: (x0,x1) => { x0.borderRadius = x1 },
      _9723: (x0,x1) => { x0.bottom = x1 },
      _9727: (x0,x1) => { x0.boxShadow = x1 },
      _9739: (x0,x1) => { x0.boxSizing = x1 },
      _9767: (x0,x1) => { x0.color = x1 },
      _9839: (x0,x1) => { x0.cursor = x1 },
      _9849: (x0,x1) => { x0.display = x1 },
      _9881: (x0,x1) => { x0.flex = x1 },
      _9885: (x0,x1) => { x0.flexDirection = x1 },
      _9889: (x0,x1) => { x0.flexGrow = x1 },
      _9893: (x0,x1) => { x0.flexWrap = x1 },
      _9913: (x0,x1) => { x0.fontFamily = x1 },
      _9925: (x0,x1) => { x0.fontSize = x1 },
      _9961: (x0,x1) => { x0.fontWeight = x1 },
      _9971: (x0,x1) => { x0.gap = x1 },
      _10007: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10013: (x0,x1) => { x0.height = x1 },
      _10063: (x0,x1) => { x0.justifyContent = x1 },
      _10069: (x0,x1) => { x0.left = x1 },
      _10071: (x0,x1) => { x0.letterSpacing = x1 },
      _10081: (x0,x1) => { x0.lineHeight = x1 },
      _10091: (x0,x1) => { x0.listStyle = x1 },
      _10099: (x0,x1) => { x0.margin = x1 },
      _10107: (x0,x1) => { x0.marginBottom = x1 },
      _10117: (x0,x1) => { x0.marginLeft = x1 },
      _10119: (x0,x1) => { x0.marginRight = x1 },
      _10121: (x0,x1) => { x0.marginTop = x1 },
      _10185: (x0,x1) => { x0.maxWidth = x1 },
      _10189: (x0,x1) => { x0.minHeight = x1 },
      _10195: (x0,x1) => { x0.minWidth = x1 },
      _10207: (x0,x1) => { x0.objectFit = x1 },
      _10241: (x0,x1) => { x0.overflow = x1 },
      _10289: (x0,x1) => { x0.padding = x1 },
      _10297: (x0,x1) => { x0.paddingBottom = x1 },
      _10309: (x0,x1) => { x0.paddingTop = x1 },
      _10327: (x0,x1) => { x0.perspective = x1 },
      _10329: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10337: (x0,x1) => { x0.pointerEvents = x1 },
      _10339: (x0,x1) => { x0.position = x1 },
      _10369: (x0,x1) => { x0.right = x1 },
      _10549: (x0,x1) => { x0.textAlign = x1 },
      _10565: (x0,x1) => { x0.textDecoration = x1 },
      _10631: (x0,x1) => { x0.top = x1 },
      _10635: (x0,x1) => { x0.transform = x1 },
      _10639: (x0,x1) => { x0.transformOrigin = x1 },
      _10641: (x0,x1) => { x0.transformStyle = x1 },
      _10643: (x0,x1) => { x0.transition = x1 },
      _10659: (x0,x1) => { x0.userSelect = x1 },
      _10703: (x0,x1) => { x0.width = x1 },
      _10731: (x0,x1) => { x0.zIndex = x1 },
      _11418: x0 => x0.width,
      _11420: x0 => x0.height,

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
