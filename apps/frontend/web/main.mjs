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
      _12: () => {
        // On browsers return `globalThis.location.href`
        if (globalThis.location != null) {
          return globalThis.location.href;
        }
        return null;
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
      _175: (handle) => clearInterval(handle),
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
      _270: (x0,x1) => x0.append(x1),
      _271: (x0,x1) => x0.appendChild(x1),
      _272: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._272(f,arguments.length,x0) }),
      _273: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _274: (x0,x1) => x0.querySelectorAll(x1),
      _275: (x0,x1) => x0.item(x1),
      _276: x0 => x0.remove(),
      _277: x0 => x0.reset(),
      _281: (x0,x1) => x0.confirm(x1),
      _285: (x0,x1) => x0.item(x1),
      _287: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _296: (x0,x1) => x0.namedItem(x1),
      _316: (x0,x1) => x0.dispatchEvent(x1),
      _326: (x0,x1,x2) => x0.prompt(x1,x2),
      _332: (x0,x1) => x0.alert(x1),
      _337: (x0,x1) => x0.item(x1),
      _348: (x0,x1) => x0.getElementById(x1),
      _366: x0 => new BroadcastChannel(x0),
      _368: (x0,x1) => x0.postMessage(x1),
      _370: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._370(f,arguments.length,x0) }),
      _371: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._371(f,arguments.length,x0) }),
      _372: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._372(f,arguments.length,x0) }),
      _373: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._373(f,arguments.length,x0) }),
      _374: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._374(f,arguments.length,x0) }),
      _375: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._375(f,arguments.length,x0) }),
      _376: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._376(f,arguments.length,x0) }),
      _377: (x0,x1) => x0.getAttribute(x1),
      _378: (x0,x1,x2) => x0.setProperty(x1,x2),
      _379: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _380: (x0,x1) => x0.add(x1),
      _381: (x0,x1) => x0.createTextNode(x1),
      _382: (x0,x1) => x0.querySelector(x1),
      _383: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _384: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._384(f,arguments.length,x0) }),
      _385: (x0,x1) => x0.closest(x1),
      _386: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._386(f,arguments.length,x0) }),
      _387: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._387(f,arguments.length,x0) }),
      _388: (x0,x1,x2) => x0.toggle(x1,x2),
      _389: x0 => x0.disconnect(),
      _390: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._390(f,arguments.length,x0,x1) }),
      _391: x0 => new MutationObserver(x0),
      _392: () => ({}),
      _393: (x0,x1,x2) => x0.observe(x1,x2),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._395(f,arguments.length,x0) }),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
      _397: (x0,x1) => x0.remove(x1),
      _398: (x0,x1) => x0.removeAttribute(x1),
      _399: (x0,x1) => x0.contains(x1),
      _400: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._400(f,arguments.length,x0) }),
      _401: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._401(f,arguments.length,x0) }),
      _402: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._402(f,arguments.length,x0) }),
      _403: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._403(f,arguments.length,x0) }),
      _404: x0 => x0.focus(),
      _405: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _406: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._406(f,arguments.length,x0) }),
      _407: (x0,x1) => x0.querySelectorAll(x1),
      _408: (x0,x1) => x0.hasAttribute(x1),
      _409: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._409(f,arguments.length,x0) }),
      _410: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._410(f,arguments.length,x0) }),
      _411: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _412: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._412(f,arguments.length,x0) }),
      _413: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._413(f,arguments.length,x0) }),
      _414: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._414(f,arguments.length,x0) }),
      _415: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._415(f,arguments.length,x0) }),
      _416: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._416(f,arguments.length,x0) }),
      _417: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._417(f,arguments.length,x0) }),
      _418: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._418(f,arguments.length,x0) }),
      _419: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._419(f,arguments.length,x0) }),
      _420: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._420(f,arguments.length,x0) }),
      _421: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._421(f,arguments.length,x0) }),
      _422: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._422(f,arguments.length,x0) }),
      _423: (x0,x1) => x0.getContext(x1),
      _424: x0 => x0.save(),
      _425: x0 => x0.beginPath(),
      _426: (x0,x1,x2) => x0.moveTo(x1,x2),
      _427: (x0,x1,x2) => x0.lineTo(x1,x2),
      _428: x0 => x0.stroke(),
      _429: x0 => x0.restore(),
      _430: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _431: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._431(f,arguments.length,x0) }),
      _432: (x0,x1) => x0.requestAnimationFrame(x1),
      _433: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _434: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _435: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._435(f,arguments.length,x0) }),
      _436: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._436(f,arguments.length,x0) }),
      _437: (x0,x1,x2) => x0.translate(x1,x2),
      _438: (x0,x1) => x0.rotate(x1),
      _439: x0 => x0.fill(),
      _441: (module,f) => finalizeWrapper(f, function() { return module.exports._441(f,arguments.length) }),
      _442: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _443: (module,f) => finalizeWrapper(f, function() { return module.exports._443(f,arguments.length) }),
      _444: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._444(f,arguments.length,x0) }),
      _448: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._448(f,arguments.length,x0) }),
      _449: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._449(f,arguments.length,x0) }),
      _450: (x0,x1) => x0.toggle(x1),
      _451: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._451(f,arguments.length,x0) }),
      _452: (x0,x1) => x0.contains(x1),
      _453: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._453(f,arguments.length,x0) }),
      _454: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._454(f,arguments.length,x0) }),
      _455: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._455(f,arguments.length,x0) }),
      _456: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._456(f,arguments.length,x0) }),
      _457: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._457(f,arguments.length,x0) }),
      _458: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._458(f,arguments.length,x0) }),
      _459: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._459(f,arguments.length,x0) }),
      _460: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._460(f,arguments.length,x0) }),
      _461: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._461(f,arguments.length,x0) }),
      _462: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._462(f,arguments.length,x0) }),
      _463: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._463(f,arguments.length,x0) }),
      _464: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._464(f,arguments.length,x0) }),
      _465: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._465(f,arguments.length,x0) }),
      _466: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._466(f,arguments.length,x0) }),
      _467: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._467(f,arguments.length,x0) }),
      _468: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._468(f,arguments.length,x0) }),
      _469: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._469(f,arguments.length,x0) }),
      _470: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._470(f,arguments.length,x0) }),
      _471: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._471(f,arguments.length,x0) }),
      _472: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._472(f,arguments.length,x0) }),
      _473: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._473(f,arguments.length,x0) }),
      _474: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._474(f,arguments.length,x0) }),
      _475: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._475(f,arguments.length,x0) }),
      _476: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._476(f,arguments.length,x0) }),
      _477: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._477(f,arguments.length,x0) }),
      _478: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._478(f,arguments.length,x0) }),
      _479: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._479(f,arguments.length,x0) }),
      _480: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._480(f,arguments.length,x0) }),
      _481: (x0,x1,x2) => x0.scale(x1,x2),
      _482: (x0,x1) => x0.getComputedStyle(x1),
      _483: (x0,x1) => x0.getPropertyValue(x1),
      _484: x0 => x0.play(),
      _485: x0 => x0.pause(),
      _486: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._486(f,arguments.length,x0) }),
      _487: x0 => x0.getBoundingClientRect(),
      _488: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._488(f,arguments.length,x0) }),
      _489: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._489(f,arguments.length,x0) }),
      _490: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._490(f,arguments.length,x0) }),
      _491: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._491(f,arguments.length,x0) }),
      _492: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._492(f,arguments.length,x0) }),
      _493: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._493(f,arguments.length,x0) }),
      _494: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._494(f,arguments.length,x0) }),
      _495: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._495(f,arguments.length,x0) }),
      _496: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _497: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._497(f,arguments.length,x0) }),
      _498: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._498(f,arguments.length,x0) }),
      _499: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._499(f,arguments.length,x0) }),
      _500: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._500(f,arguments.length,x0) }),
      _501: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._501(f,arguments.length,x0) }),
      _502: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._502(f,arguments.length,x0) }),
      _503: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._503(f,arguments.length,x0) }),
      _504: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._504(f,arguments.length,x0) }),
      _505: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._505(f,arguments.length,x0) }),
      _506: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._506(f,arguments.length,x0) }),
      _507: (x0,x1) => x0.removeProperty(x1),
      _508: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._508(f,arguments.length,x0) }),
      _509: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._509(f,arguments.length,x0) }),
      _510: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._510(f,arguments.length,x0) }),
      _511: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._511(f,arguments.length,x0) }),
      _512: x0 => x0.scrollIntoView(),
      _513: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._513(f,arguments.length,x0) }),
      _514: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._514(f,arguments.length,x0) }),
      _515: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._515(f,arguments.length,x0) }),
      _516: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._516(f,arguments.length,x0) }),
      _517: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._517(f,arguments.length,x0) }),
      _518: x0 => ({once: x0}),
      _519: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._519(f,arguments.length,x0) }),
      _520: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._520(f,arguments.length,x0) }),
      _521: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._521(f,arguments.length,x0) }),
      _522: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._522(f,arguments.length,x0) }),
      _523: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._523(f,arguments.length,x0) }),
      _524: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._524(f,arguments.length,x0) }),
      _525: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._525(f,arguments.length,x0) }),
      _526: (x0,x1,x2) => x0.setItem(x1,x2),
      _527: (x0,x1) => x0.getItem(x1),
      _528: (x0,x1) => x0.removeItem(x1),
      _529: x0 => new CustomEvent(x0),
      _530: (x0,x1,x2) => x0.open(x1,x2),
      _531: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._531(f,arguments.length,x0) }),
      _532: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._532(f,arguments.length,x0) }),
      _533: () => new FormData(),
      _534: (x0,x1,x2) => x0.append(x1,x2),
      _535: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._535(f,arguments.length,x0) }),
      _536: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._536(f,arguments.length,x0) }),
      _540: o => o instanceof Array,
      _550: a => a.length,
      _552: (a, i) => a[i],
      _555: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _558: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _559: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _560: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _561: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _562: o => o instanceof Uint8ClampedArray,
      _563: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _564: o => o instanceof Uint16Array,
      _565: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _566: o => o instanceof Int16Array,
      _567: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _568: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _569: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _570: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _571: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _574: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _575: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _576: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _577: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _578: (a, i) => a.push(i),
      _579: (t, s) => t.set(s),
      _581: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _583: o => o.buffer,
      _584: o => o.byteOffset,
      _585: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _586: (b, o) => new DataView(b, o),
      _587: (b, o, l) => new DataView(b, o, l),
      _588: Function.prototype.call.bind(DataView.prototype.getUint8),
      _589: Function.prototype.call.bind(DataView.prototype.setUint8),
      _590: Function.prototype.call.bind(DataView.prototype.getInt8),
      _591: Function.prototype.call.bind(DataView.prototype.setInt8),
      _592: Function.prototype.call.bind(DataView.prototype.getUint16),
      _593: Function.prototype.call.bind(DataView.prototype.setUint16),
      _594: Function.prototype.call.bind(DataView.prototype.getInt16),
      _595: Function.prototype.call.bind(DataView.prototype.setInt16),
      _596: Function.prototype.call.bind(DataView.prototype.getUint32),
      _597: Function.prototype.call.bind(DataView.prototype.setUint32),
      _598: Function.prototype.call.bind(DataView.prototype.getInt32),
      _599: Function.prototype.call.bind(DataView.prototype.setInt32),
      _604: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _605: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _606: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _607: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _608: Function.prototype.call.bind(Number.prototype.toString),
      _609: Function.prototype.call.bind(BigInt.prototype.toString),
      _610: Function.prototype.call.bind(Number.prototype.toString),
      _611: (d, digits) => d.toFixed(digits),
      _614: (d, precision) => d.toPrecision(precision),
      _649: (x0,x1) => { x0.onerror = x1 },
      _651: (x0,x1) => { x0.onload = x1 },
      _668: x0 => x0.status,
      _673: x0 => x0.responseText,
      _716: (x0,x1) => { x0.title = x1 },
      _737: (x0,x1) => { x0.innerText = x1 },
      _745: x0 => x0.offsetWidth,
      _746: x0 => x0.offsetHeight,
      _747: x0 => x0.style,
      _944: x0 => x0.dataset,
      _950: (x0,x1) => { x0.tabIndex = x1 },
      _952: (x0,x1,x2) => { x0[x1] = x2 },
      _1000: x0 => x0.content,
      _1104: (x0,x1) => { x0.target = x1 },
      _1131: (x0,x1) => { x0.href = x1 },
      _1177: (x0,x1) => { x0.alt = x1 },
      _1179: (x0,x1) => { x0.src = x1 },
      _1203: (x0,x1) => { x0.loading = x1 },
      _1224: (x0,x1) => { x0.src = x1 },
      _1231: (x0,x1) => { x0.allow = x1 },
      _1353: (x0,x1) => { x0.src = x1 },
      _1361: (x0,x1) => { x0.preload = x1 },
      _1365: x0 => x0.currentTime,
      _1366: (x0,x1) => { x0.currentTime = x1 },
      _1367: x0 => x0.duration,
      _1368: x0 => x0.paused,
      _1383: (x0,x1) => { x0.controls = x1 },
      _1657: x0 => x0.elements,
      _1661: (x0,x1) => { x0.htmlFor = x1 },
      _1680: x0 => x0.checked,
      _1681: (x0,x1) => { x0.checked = x1 },
      _1687: x0 => x0.files,
      _1709: (x0,x1) => { x0.min = x1 },
      _1714: x0 => x0.name,
      _1715: (x0,x1) => { x0.name = x1 },
      _1719: (x0,x1) => { x0.placeholder = x1 },
      _1723: (x0,x1) => { x0.required = x1 },
      _1729: (x0,x1) => { x0.step = x1 },
      _1730: x0 => x0.type,
      _1731: (x0,x1) => { x0.type = x1 },
      _1734: x0 => x0.value,
      _1735: (x0,x1) => { x0.value = x1 },
      _1746: x0 => x0.selectionStart,
      _1769: (x0,x1) => { x0.disabled = x1 },
      _1784: (x0,x1) => { x0.type = x1 },
      _1824: x0 => x0.value,
      _1868: x0 => x0.name,
      _1869: (x0,x1) => { x0.name = x1 },
      _1871: (x0,x1) => { x0.placeholder = x1 },
      _1875: (x0,x1) => { x0.required = x1 },
      _1877: (x0,x1) => { x0.rows = x1 },
      _1883: x0 => x0.value,
      _2006: x0 => x0.content,
      _2026: x0 => x0.width,
      _2027: (x0,x1) => { x0.width = x1 },
      _2028: x0 => x0.height,
      _2029: (x0,x1) => { x0.height = x1 },
      _2083: (x0,x1) => { x0.strokeStyle = x1 },
      _2085: (x0,x1) => { x0.fillStyle = x1 },
      _2097: (x0,x1) => { x0.lineWidth = x1 },
      _2099: (x0,x1) => { x0.lineCap = x1 },
      _2437: () => globalThis.window,
      _2473: x0 => x0.document,
      _2476: x0 => x0.location,
      _2477: x0 => x0.history,
      _2504: x0 => x0.scrollY,
      _2511: x0 => x0.devicePixelRatio,
      _2759: x0 => x0.localStorage,
      _2767: x0 => x0.href,
      _2768: (x0,x1) => { x0.href = x1 },
      _2774: x0 => x0.hostname,
      _2778: x0 => x0.pathname,
      _2782: x0 => x0.hash,
      _2934: x0 => x0.data,
      _2981: (x0,x1) => { x0.onmessage = x1 },
      _3306: x0 => x0.readyState,
      _3315: x0 => x0.protocol,
      _3319: (x0,x1) => { x0.binaryType = x1 },
      _3322: x0 => x0.code,
      _3323: x0 => x0.reason,
      _4990: x0 => x0.type,
      _4991: x0 => x0.target,
      _5040: x0 => x0.length,
      _5042: x0 => x0.length,
      _5046: (x0,x1) => { x0.childList = x1 },
      _5052: (x0,x1) => { x0.subtree = x1 },
      _5078: x0 => x0.nodeType,
      _5081: x0 => x0.isConnected,
      _5083: x0 => x0.parentNode,
      _5085: x0 => x0.childNodes,
      _5086: x0 => x0.firstChild,
      _5093: (x0,x1) => { x0.textContent = x1 },
      _5097: () => globalThis.document,
      _5154: x0 => x0.documentElement,
      _5156: x0 => x0.scrollingElement,
      _5166: x0 => x0.referrer,
      _5170: x0 => x0.readyState,
      _5172: (x0,x1) => { x0.title = x1 },
      _5175: x0 => x0.body,
      _5177: x0 => x0.head,
      _5501: x0 => x0.tagName,
      _5503: (x0,x1) => { x0.id = x1 },
      _5505: (x0,x1) => { x0.className = x1 },
      _5506: x0 => x0.classList,
      _5513: (x0,x1) => { x0.scrollTop = x1 },
      _5520: x0 => x0.clientWidth,
      _5521: x0 => x0.clientHeight,
      _5526: x0 => x0.innerHTML,
      _5527: (x0,x1) => { x0.innerHTML = x1 },
      _5530: x0 => x0.children,
      _5532: x0 => x0.lastElementChild,
      _5832: x0 => x0.clientX,
      _5931: x0 => x0.key,
      _7044: x0 => x0.length,
      _9580: (x0,x1) => { x0.alignItems = x1 },
      _9626: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9628: (x0,x1) => { x0.background = x1 },
      _9636: (x0,x1) => { x0.backgroundColor = x1 },
      _9638: (x0,x1) => { x0.backgroundImage = x1 },
      _9642: (x0,x1) => { x0.backgroundPosition = x1 },
      _9654: (x0,x1) => { x0.backgroundSize = x1 },
      _9682: (x0,x1) => { x0.border = x1 },
      _9712: (x0,x1) => { x0.borderBottom = x1 },
      _9798: (x0,x1) => { x0.borderRadius = x1 },
      _9834: (x0,x1) => { x0.bottom = x1 },
      _9838: (x0,x1) => { x0.boxShadow = x1 },
      _9850: (x0,x1) => { x0.boxSizing = x1 },
      _9878: (x0,x1) => { x0.color = x1 },
      _9950: (x0,x1) => { x0.cursor = x1 },
      _9960: (x0,x1) => { x0.display = x1 },
      _9992: (x0,x1) => { x0.flex = x1 },
      _9996: (x0,x1) => { x0.flexDirection = x1 },
      _10000: (x0,x1) => { x0.flexGrow = x1 },
      _10004: (x0,x1) => { x0.flexWrap = x1 },
      _10024: (x0,x1) => { x0.fontFamily = x1 },
      _10036: (x0,x1) => { x0.fontSize = x1 },
      _10072: (x0,x1) => { x0.fontWeight = x1 },
      _10082: (x0,x1) => { x0.gap = x1 },
      _10118: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10123: x0 => x0.height,
      _10124: (x0,x1) => { x0.height = x1 },
      _10156: (x0,x1) => { x0.inset = x1 },
      _10174: (x0,x1) => { x0.justifyContent = x1 },
      _10180: (x0,x1) => { x0.left = x1 },
      _10182: (x0,x1) => { x0.letterSpacing = x1 },
      _10192: (x0,x1) => { x0.lineHeight = x1 },
      _10202: (x0,x1) => { x0.listStyle = x1 },
      _10210: (x0,x1) => { x0.margin = x1 },
      _10218: (x0,x1) => { x0.marginBottom = x1 },
      _10228: (x0,x1) => { x0.marginLeft = x1 },
      _10230: (x0,x1) => { x0.marginRight = x1 },
      _10232: (x0,x1) => { x0.marginTop = x1 },
      _10296: (x0,x1) => { x0.maxWidth = x1 },
      _10300: (x0,x1) => { x0.minHeight = x1 },
      _10306: (x0,x1) => { x0.minWidth = x1 },
      _10318: (x0,x1) => { x0.objectFit = x1 },
      _10352: (x0,x1) => { x0.overflow = x1 },
      _10400: (x0,x1) => { x0.padding = x1 },
      _10408: (x0,x1) => { x0.paddingBottom = x1 },
      _10420: (x0,x1) => { x0.paddingTop = x1 },
      _10438: (x0,x1) => { x0.perspective = x1 },
      _10440: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10448: (x0,x1) => { x0.pointerEvents = x1 },
      _10450: (x0,x1) => { x0.position = x1 },
      _10480: (x0,x1) => { x0.right = x1 },
      _10660: (x0,x1) => { x0.textAlign = x1 },
      _10676: (x0,x1) => { x0.textDecoration = x1 },
      _10742: (x0,x1) => { x0.top = x1 },
      _10746: (x0,x1) => { x0.transform = x1 },
      _10750: (x0,x1) => { x0.transformOrigin = x1 },
      _10752: (x0,x1) => { x0.transformStyle = x1 },
      _10754: (x0,x1) => { x0.transition = x1 },
      _10770: (x0,x1) => { x0.userSelect = x1 },
      _10814: (x0,x1) => { x0.width = x1 },
      _10842: (x0,x1) => { x0.zIndex = x1 },
      _11522: x0 => x0.left,
      _11529: x0 => x0.width,
      _11531: x0 => x0.height,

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
