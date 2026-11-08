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
      _277: (x0,x1) => x0.querySelectorAll(x1),
      _278: (x0,x1) => x0.item(x1),
      _283: (x0,x1) => x0.item(x1),
      _285: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _293: (x0,x1) => x0.dispatchEvent(x1),
      _321: (x0,x1) => x0.contains(x1),
      _322: (x0,x1) => x0.remove(x1),
      _323: (x0,x1) => x0.add(x1),
      _325: (x0,x1) => x0.getElementById(x1),
      _342: x0 => new BroadcastChannel(x0),
      _344: (x0,x1) => x0.postMessage(x1),
      _346: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._346(f,arguments.length,x0) }),
      _347: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._347(f,arguments.length,x0) }),
      _348: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._348(f,arguments.length,x0) }),
      _349: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._349(f,arguments.length,x0) }),
      _350: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._350(f,arguments.length,x0) }),
      _351: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._351(f,arguments.length,x0) }),
      _352: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._352(f,arguments.length,x0) }),
      _353: (x0,x1) => x0.alert(x1),
      _354: (x0,x1) => x0.getAttribute(x1),
      _355: (x0,x1,x2) => x0.setProperty(x1,x2),
      _356: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _357: (x0,x1) => x0.getContext(x1),
      _358: x0 => x0.save(),
      _359: x0 => x0.beginPath(),
      _360: (x0,x1,x2) => x0.moveTo(x1,x2),
      _361: (x0,x1,x2) => x0.lineTo(x1,x2),
      _362: x0 => x0.stroke(),
      _363: x0 => x0.restore(),
      _364: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _365: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._365(f,arguments.length,x0) }),
      _366: (x0,x1) => x0.requestAnimationFrame(x1),
      _367: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _368: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _369: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._369(f,arguments.length,x0) }),
      _370: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._370(f,arguments.length,x0) }),
      _371: (x0,x1,x2) => x0.translate(x1,x2),
      _372: (x0,x1) => x0.rotate(x1),
      _373: x0 => x0.fill(),
      _375: (module,f) => finalizeWrapper(f, function() { return module.exports._375(f,arguments.length) }),
      _376: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _377: (module,f) => finalizeWrapper(f, function() { return module.exports._377(f,arguments.length) }),
      _378: x0 => new CustomEvent(x0),
      _379: (x0,x1) => x0.getItem(x1),
      _380: (x0,x1,x2) => x0.setItem(x1,x2),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._382(f,arguments.length,x0) }),
      _383: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._383(f,arguments.length,x0) }),
      _384: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._384(f,arguments.length,x0) }),
      _385: (x0,x1) => x0.querySelector(x1),
      _386: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._386(f,arguments.length,x0) }),
      _387: (x0,x1) => x0.namedItem(x1),
      _388: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._388(f,arguments.length,x0) }),
      _389: (x0,x1,x2) => x0.scale(x1,x2),
      _390: x0 => x0.play(),
      _391: x0 => x0.pause(),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: x0 => x0.getBoundingClientRect(),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._395(f,arguments.length,x0) }),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
      _397: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._397(f,arguments.length,x0) }),
      _398: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._398(f,arguments.length,x0) }),
      _399: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._399(f,arguments.length,x0) }),
      _400: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._400(f,arguments.length,x0) }),
      _401: x0 => x0.reset(),
      _402: (x0,x1) => x0.createTextNode(x1),
      _403: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _404: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._404(f,arguments.length,x0) }),
      _405: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._405(f,arguments.length,x0) }),
      _406: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._406(f,arguments.length,x0) }),
      _407: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._407(f,arguments.length,x0) }),
      _408: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._408(f,arguments.length,x0) }),
      _409: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._409(f,arguments.length,x0) }),
      _410: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._410(f,arguments.length,x0) }),
      _411: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._411(f,arguments.length,x0) }),
      _412: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._412(f,arguments.length,x0) }),
      _413: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._413(f,arguments.length,x0) }),
      _414: (x0,x1,x2) => x0.toggle(x1,x2),
      _415: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._415(f,arguments.length,x0) }),
      _416: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._416(f,arguments.length,x0) }),
      _417: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._417(f,arguments.length,x0) }),
      _418: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._418(f,arguments.length,x0) }),
      _419: x0 => x0.scrollIntoView(),
      _420: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._420(f,arguments.length,x0) }),
      _421: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._421(f,arguments.length,x0) }),
      _422: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._422(f,arguments.length,x0) }),
      _423: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._423(f,arguments.length,x0) }),
      _424: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._424(f,arguments.length,x0) }),
      _425: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._425(f,arguments.length,x0) }),
      _426: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._426(f,arguments.length,x0) }),
      _427: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._427(f,arguments.length,x0) }),
      _428: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._428(f,arguments.length,x0) }),
      _429: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._429(f,arguments.length,x0) }),
      _430: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._430(f,arguments.length,x0) }),
      _431: (x0,x1) => x0.toggle(x1),
      _432: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._432(f,arguments.length,x0) }),
      _433: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._433(f,arguments.length,x0) }),
      _434: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._434(f,arguments.length,x0) }),
      _435: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._435(f,arguments.length,x0) }),
      _436: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._436(f,arguments.length,x0) }),
      _437: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._437(f,arguments.length,x0) }),
      _438: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._438(f,arguments.length,x0) }),
      _439: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._439(f,arguments.length,x0) }),
      _440: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._440(f,arguments.length,x0) }),
      _441: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._441(f,arguments.length,x0) }),
      _442: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._442(f,arguments.length,x0) }),
      _443: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._443(f,arguments.length,x0) }),
      _444: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._444(f,arguments.length,x0) }),
      _445: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._445(f,arguments.length,x0) }),
      _446: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._446(f,arguments.length,x0) }),
      _447: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._447(f,arguments.length,x0) }),
      _448: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._448(f,arguments.length,x0) }),
      _449: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._449(f,arguments.length,x0) }),
      _450: (x0,x1) => x0.removeItem(x1),
      _451: (x0,x1,x2) => x0.open(x1,x2),
      _452: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._452(f,arguments.length,x0) }),
      _453: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._453(f,arguments.length,x0) }),
      _461: o => o instanceof Array,
      _471: a => a.length,
      _473: (a, i) => a[i],
      _476: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _479: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _480: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _481: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _482: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _483: o => o instanceof Uint8ClampedArray,
      _484: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _485: o => o instanceof Uint16Array,
      _486: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _487: o => o instanceof Int16Array,
      _488: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _489: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _490: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _491: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _492: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _495: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _496: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _497: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _498: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _499: (a, i) => a.push(i),
      _500: (t, s) => t.set(s),
      _502: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _504: o => o.buffer,
      _505: o => o.byteOffset,
      _506: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _507: (b, o) => new DataView(b, o),
      _508: (b, o, l) => new DataView(b, o, l),
      _509: Function.prototype.call.bind(DataView.prototype.getUint8),
      _510: Function.prototype.call.bind(DataView.prototype.setUint8),
      _511: Function.prototype.call.bind(DataView.prototype.getInt8),
      _512: Function.prototype.call.bind(DataView.prototype.setInt8),
      _513: Function.prototype.call.bind(DataView.prototype.getUint16),
      _514: Function.prototype.call.bind(DataView.prototype.setUint16),
      _515: Function.prototype.call.bind(DataView.prototype.getInt16),
      _516: Function.prototype.call.bind(DataView.prototype.setInt16),
      _517: Function.prototype.call.bind(DataView.prototype.getUint32),
      _518: Function.prototype.call.bind(DataView.prototype.setUint32),
      _519: Function.prototype.call.bind(DataView.prototype.getInt32),
      _520: Function.prototype.call.bind(DataView.prototype.setInt32),
      _525: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _526: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _527: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _528: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _529: Function.prototype.call.bind(Number.prototype.toString),
      _530: Function.prototype.call.bind(BigInt.prototype.toString),
      _531: Function.prototype.call.bind(Number.prototype.toString),
      _532: (d, digits) => d.toFixed(digits),
      _570: (x0,x1) => { x0.onerror = x1 },
      _572: (x0,x1) => { x0.onload = x1 },
      _589: x0 => x0.status,
      _594: x0 => x0.responseText,
      _637: (x0,x1) => { x0.title = x1 },
      _658: (x0,x1) => { x0.innerText = x1 },
      _666: x0 => x0.offsetWidth,
      _667: x0 => x0.offsetHeight,
      _668: x0 => x0.style,
      _865: x0 => x0.dataset,
      _873: (x0,x1,x2) => { x0[x1] = x2 },
      _921: x0 => x0.content,
      _1025: (x0,x1) => { x0.target = x1 },
      _1052: (x0,x1) => { x0.href = x1 },
      _1098: (x0,x1) => { x0.alt = x1 },
      _1100: (x0,x1) => { x0.src = x1 },
      _1124: (x0,x1) => { x0.loading = x1 },
      _1145: (x0,x1) => { x0.src = x1 },
      _1152: (x0,x1) => { x0.allow = x1 },
      _1274: (x0,x1) => { x0.src = x1 },
      _1282: (x0,x1) => { x0.preload = x1 },
      _1286: x0 => x0.currentTime,
      _1287: (x0,x1) => { x0.currentTime = x1 },
      _1288: x0 => x0.duration,
      _1289: x0 => x0.paused,
      _1304: (x0,x1) => { x0.controls = x1 },
      _1578: x0 => x0.elements,
      _1582: (x0,x1) => { x0.htmlFor = x1 },
      _1601: x0 => x0.checked,
      _1602: (x0,x1) => { x0.checked = x1 },
      _1630: (x0,x1) => { x0.min = x1 },
      _1635: x0 => x0.name,
      _1636: (x0,x1) => { x0.name = x1 },
      _1640: (x0,x1) => { x0.placeholder = x1 },
      _1644: (x0,x1) => { x0.required = x1 },
      _1650: (x0,x1) => { x0.step = x1 },
      _1651: x0 => x0.type,
      _1652: (x0,x1) => { x0.type = x1 },
      _1655: x0 => x0.value,
      _1656: (x0,x1) => { x0.value = x1 },
      _1690: (x0,x1) => { x0.disabled = x1 },
      _1705: (x0,x1) => { x0.type = x1 },
      _1789: x0 => x0.name,
      _1790: (x0,x1) => { x0.name = x1 },
      _1792: (x0,x1) => { x0.placeholder = x1 },
      _1796: (x0,x1) => { x0.required = x1 },
      _1798: (x0,x1) => { x0.rows = x1 },
      _1804: x0 => x0.value,
      _1947: x0 => x0.width,
      _1948: (x0,x1) => { x0.width = x1 },
      _1949: x0 => x0.height,
      _1950: (x0,x1) => { x0.height = x1 },
      _2004: (x0,x1) => { x0.strokeStyle = x1 },
      _2006: (x0,x1) => { x0.fillStyle = x1 },
      _2018: (x0,x1) => { x0.lineWidth = x1 },
      _2020: (x0,x1) => { x0.lineCap = x1 },
      _2358: () => globalThis.window,
      _2394: x0 => x0.document,
      _2397: x0 => x0.location,
      _2432: x0 => x0.devicePixelRatio,
      _2680: x0 => x0.localStorage,
      _2688: x0 => x0.href,
      _2689: (x0,x1) => { x0.href = x1 },
      _2695: x0 => x0.hostname,
      _2699: x0 => x0.pathname,
      _2856: x0 => x0.data,
      _2903: (x0,x1) => { x0.onmessage = x1 },
      _3228: x0 => x0.readyState,
      _3237: x0 => x0.protocol,
      _3241: (x0,x1) => { x0.binaryType = x1 },
      _3244: x0 => x0.code,
      _3245: x0 => x0.reason,
      _4913: x0 => x0.target,
      _4962: x0 => x0.length,
      _4964: x0 => x0.length,
      _5008: x0 => x0.parentNode,
      _5011: x0 => x0.firstChild,
      _5018: (x0,x1) => { x0.textContent = x1 },
      _5022: () => globalThis.document,
      _5081: x0 => x0.documentElement,
      _5093: x0 => x0.referrer,
      _5099: (x0,x1) => { x0.title = x1 },
      _5102: x0 => x0.body,
      _5104: x0 => x0.head,
      _5433: (x0,x1) => { x0.id = x1 },
      _5435: (x0,x1) => { x0.className = x1 },
      _5436: x0 => x0.classList,
      _5450: x0 => x0.clientWidth,
      _5451: x0 => x0.clientHeight,
      _5457: (x0,x1) => { x0.innerHTML = x1 },
      _5462: x0 => x0.lastElementChild,
      _5763: x0 => x0.clientX,
      _5862: x0 => x0.key,
      _9513: (x0,x1) => { x0.alignItems = x1 },
      _9559: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9561: (x0,x1) => { x0.background = x1 },
      _9569: (x0,x1) => { x0.backgroundColor = x1 },
      _9571: (x0,x1) => { x0.backgroundImage = x1 },
      _9575: (x0,x1) => { x0.backgroundPosition = x1 },
      _9587: (x0,x1) => { x0.backgroundSize = x1 },
      _9615: (x0,x1) => { x0.border = x1 },
      _9645: (x0,x1) => { x0.borderBottom = x1 },
      _9731: (x0,x1) => { x0.borderRadius = x1 },
      _9767: (x0,x1) => { x0.bottom = x1 },
      _9771: (x0,x1) => { x0.boxShadow = x1 },
      _9783: (x0,x1) => { x0.boxSizing = x1 },
      _9811: (x0,x1) => { x0.color = x1 },
      _9883: (x0,x1) => { x0.cursor = x1 },
      _9893: (x0,x1) => { x0.display = x1 },
      _9925: (x0,x1) => { x0.flex = x1 },
      _9929: (x0,x1) => { x0.flexDirection = x1 },
      _9933: (x0,x1) => { x0.flexGrow = x1 },
      _9937: (x0,x1) => { x0.flexWrap = x1 },
      _9957: (x0,x1) => { x0.fontFamily = x1 },
      _9969: (x0,x1) => { x0.fontSize = x1 },
      _10005: (x0,x1) => { x0.fontWeight = x1 },
      _10015: (x0,x1) => { x0.gap = x1 },
      _10051: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10057: (x0,x1) => { x0.height = x1 },
      _10089: (x0,x1) => { x0.inset = x1 },
      _10107: (x0,x1) => { x0.justifyContent = x1 },
      _10113: (x0,x1) => { x0.left = x1 },
      _10115: (x0,x1) => { x0.letterSpacing = x1 },
      _10125: (x0,x1) => { x0.lineHeight = x1 },
      _10135: (x0,x1) => { x0.listStyle = x1 },
      _10143: (x0,x1) => { x0.margin = x1 },
      _10151: (x0,x1) => { x0.marginBottom = x1 },
      _10161: (x0,x1) => { x0.marginLeft = x1 },
      _10163: (x0,x1) => { x0.marginRight = x1 },
      _10165: (x0,x1) => { x0.marginTop = x1 },
      _10229: (x0,x1) => { x0.maxWidth = x1 },
      _10233: (x0,x1) => { x0.minHeight = x1 },
      _10239: (x0,x1) => { x0.minWidth = x1 },
      _10251: (x0,x1) => { x0.objectFit = x1 },
      _10285: (x0,x1) => { x0.overflow = x1 },
      _10333: (x0,x1) => { x0.padding = x1 },
      _10341: (x0,x1) => { x0.paddingBottom = x1 },
      _10353: (x0,x1) => { x0.paddingTop = x1 },
      _10371: (x0,x1) => { x0.perspective = x1 },
      _10373: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10381: (x0,x1) => { x0.pointerEvents = x1 },
      _10383: (x0,x1) => { x0.position = x1 },
      _10413: (x0,x1) => { x0.right = x1 },
      _10593: (x0,x1) => { x0.textAlign = x1 },
      _10609: (x0,x1) => { x0.textDecoration = x1 },
      _10675: (x0,x1) => { x0.top = x1 },
      _10679: (x0,x1) => { x0.transform = x1 },
      _10683: (x0,x1) => { x0.transformOrigin = x1 },
      _10685: (x0,x1) => { x0.transformStyle = x1 },
      _10687: (x0,x1) => { x0.transition = x1 },
      _10703: (x0,x1) => { x0.userSelect = x1 },
      _10747: (x0,x1) => { x0.width = x1 },
      _10775: (x0,x1) => { x0.zIndex = x1 },
      _11455: x0 => x0.left,
      _11462: x0 => x0.width,
      _11464: x0 => x0.height,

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
