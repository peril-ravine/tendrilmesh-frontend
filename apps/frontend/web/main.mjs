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
      _270: (x0,x1) => x0.appendChild(x1),
      _271: x0 => x0.remove(),
      _273: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _276: (x0,x1) => x0.append(x1),
      _277: (x0,x1) => x0.querySelectorAll(x1),
      _278: (x0,x1) => x0.item(x1),
      _279: (x0,x1) => x0.confirm(x1),
      _295: (x0,x1) => x0.querySelector(x1),
      _296: (x0,x1) => x0.alert(x1),
      _306: (x0,x1) => x0.item(x1),
      _308: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _317: (x0,x1) => x0.namedItem(x1),
      _318: x0 => x0.reset(),
      _338: (x0,x1) => x0.dispatchEvent(x1),
      _348: (x0,x1,x2) => x0.prompt(x1,x2),
      _369: (x0,x1) => x0.contains(x1),
      _370: (x0,x1) => x0.getElementById(x1),
      _388: x0 => new BroadcastChannel(x0),
      _390: (x0,x1) => x0.postMessage(x1),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._393(f,arguments.length,x0) }),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._395(f,arguments.length,x0) }),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
      _397: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._397(f,arguments.length,x0) }),
      _398: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._398(f,arguments.length,x0) }),
      _399: (x0,x1) => x0.getAttribute(x1),
      _400: (x0,x1,x2) => x0.setProperty(x1,x2),
      _401: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _402: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._402(f,arguments.length,x0) }),
      _403: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _404: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._404(f,arguments.length,x0) }),
      _405: (x0,x1) => x0.closest(x1),
      _406: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._406(f,arguments.length,x0) }),
      _407: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._407(f,arguments.length,x0) }),
      _408: (x0,x1,x2) => x0.toggle(x1,x2),
      _409: (x0,x1) => x0.getContext(x1),
      _410: x0 => x0.save(),
      _411: x0 => x0.beginPath(),
      _412: (x0,x1,x2) => x0.moveTo(x1,x2),
      _413: (x0,x1,x2) => x0.lineTo(x1,x2),
      _414: x0 => x0.stroke(),
      _415: x0 => x0.restore(),
      _416: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _417: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._417(f,arguments.length,x0) }),
      _418: (x0,x1) => x0.requestAnimationFrame(x1),
      _419: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _420: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _421: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._421(f,arguments.length,x0) }),
      _422: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._422(f,arguments.length,x0) }),
      _423: (x0,x1,x2) => x0.translate(x1,x2),
      _424: (x0,x1) => x0.rotate(x1),
      _425: x0 => x0.fill(),
      _427: (module,f) => finalizeWrapper(f, function() { return module.exports._427(f,arguments.length) }),
      _428: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _429: (module,f) => finalizeWrapper(f, function() { return module.exports._429(f,arguments.length) }),
      _430: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._430(f,arguments.length,x0) }),
      _434: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._434(f,arguments.length,x0) }),
      _435: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._435(f,arguments.length,x0) }),
      _436: (x0,x1) => x0.toggle(x1),
      _437: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._437(f,arguments.length,x0) }),
      _438: (x0,x1) => x0.add(x1),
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
      _450: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._450(f,arguments.length,x0) }),
      _451: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._451(f,arguments.length,x0) }),
      _452: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._452(f,arguments.length,x0) }),
      _453: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._453(f,arguments.length,x0) }),
      _454: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._454(f,arguments.length,x0) }),
      _455: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._455(f,arguments.length,x0) }),
      _456: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._456(f,arguments.length,x0) }),
      _457: (x0,x1) => x0.remove(x1),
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
      _473: x0 => x0.focus(),
      _474: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _475: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._475(f,arguments.length,x0) }),
      _476: (x0,x1) => x0.querySelectorAll(x1),
      _477: (x0,x1) => x0.hasAttribute(x1),
      _478: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._478(f,arguments.length,x0) }),
      _479: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._479(f,arguments.length,x0) }),
      _480: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _481: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._481(f,arguments.length,x0) }),
      _482: (x0,x1) => x0.createTextNode(x1),
      _483: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._483(f,arguments.length,x0) }),
      _484: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._484(f,arguments.length,x0) }),
      _485: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._485(f,arguments.length,x0) }),
      _486: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._486(f,arguments.length,x0) }),
      _487: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._487(f,arguments.length,x0) }),
      _488: (x0,x1,x2) => x0.scale(x1,x2),
      _489: (x0,x1) => x0.getComputedStyle(x1),
      _490: (x0,x1) => x0.getPropertyValue(x1),
      _491: x0 => x0.play(),
      _492: x0 => x0.pause(),
      _493: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._493(f,arguments.length,x0) }),
      _494: x0 => x0.getBoundingClientRect(),
      _495: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._495(f,arguments.length,x0) }),
      _496: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._496(f,arguments.length,x0) }),
      _497: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._497(f,arguments.length,x0) }),
      _498: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._498(f,arguments.length,x0) }),
      _499: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._499(f,arguments.length,x0) }),
      _500: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._500(f,arguments.length,x0) }),
      _501: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._501(f,arguments.length,x0) }),
      _502: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._502(f,arguments.length,x0) }),
      _503: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _504: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._504(f,arguments.length,x0) }),
      _505: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._505(f,arguments.length,x0) }),
      _506: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._506(f,arguments.length,x0) }),
      _507: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._507(f,arguments.length,x0) }),
      _508: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._508(f,arguments.length,x0) }),
      _509: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._509(f,arguments.length,x0) }),
      _510: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._510(f,arguments.length,x0) }),
      _511: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._511(f,arguments.length,x0) }),
      _512: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._512(f,arguments.length,x0) }),
      _513: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._513(f,arguments.length,x0) }),
      _514: (x0,x1) => x0.removeProperty(x1),
      _515: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._515(f,arguments.length,x0) }),
      _516: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._516(f,arguments.length,x0) }),
      _517: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._517(f,arguments.length,x0) }),
      _518: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._518(f,arguments.length,x0) }),
      _519: x0 => x0.scrollIntoView(),
      _520: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._520(f,arguments.length,x0) }),
      _521: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._521(f,arguments.length,x0) }),
      _522: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._522(f,arguments.length,x0) }),
      _523: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._523(f,arguments.length,x0) }),
      _524: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._524(f,arguments.length,x0) }),
      _525: x0 => ({once: x0}),
      _526: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._526(f,arguments.length,x0) }),
      _527: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._527(f,arguments.length,x0) }),
      _528: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._528(f,arguments.length,x0) }),
      _529: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._529(f,arguments.length,x0) }),
      _530: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._530(f,arguments.length,x0) }),
      _531: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._531(f,arguments.length,x0) }),
      _532: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._532(f,arguments.length,x0) }),
      _533: (x0,x1,x2) => x0.setItem(x1,x2),
      _534: (x0,x1) => x0.getItem(x1),
      _535: (x0,x1) => x0.removeItem(x1),
      _536: x0 => new CustomEvent(x0),
      _537: (x0,x1,x2) => x0.open(x1,x2),
      _538: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._538(f,arguments.length,x0) }),
      _539: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._539(f,arguments.length,x0) }),
      _547: o => o instanceof Array,
      _557: a => a.length,
      _559: (a, i) => a[i],
      _562: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _565: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _566: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _567: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _568: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _569: o => o instanceof Uint8ClampedArray,
      _570: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _571: o => o instanceof Uint16Array,
      _572: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _573: o => o instanceof Int16Array,
      _574: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _575: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _576: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _577: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _578: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _581: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _582: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _583: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _584: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _585: (a, i) => a.push(i),
      _586: (t, s) => t.set(s),
      _588: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _590: o => o.buffer,
      _591: o => o.byteOffset,
      _592: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _593: (b, o) => new DataView(b, o),
      _594: (b, o, l) => new DataView(b, o, l),
      _595: Function.prototype.call.bind(DataView.prototype.getUint8),
      _596: Function.prototype.call.bind(DataView.prototype.setUint8),
      _597: Function.prototype.call.bind(DataView.prototype.getInt8),
      _598: Function.prototype.call.bind(DataView.prototype.setInt8),
      _599: Function.prototype.call.bind(DataView.prototype.getUint16),
      _600: Function.prototype.call.bind(DataView.prototype.setUint16),
      _601: Function.prototype.call.bind(DataView.prototype.getInt16),
      _602: Function.prototype.call.bind(DataView.prototype.setInt16),
      _603: Function.prototype.call.bind(DataView.prototype.getUint32),
      _604: Function.prototype.call.bind(DataView.prototype.setUint32),
      _605: Function.prototype.call.bind(DataView.prototype.getInt32),
      _606: Function.prototype.call.bind(DataView.prototype.setInt32),
      _611: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _612: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _613: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _614: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _615: Function.prototype.call.bind(Number.prototype.toString),
      _616: Function.prototype.call.bind(BigInt.prototype.toString),
      _617: Function.prototype.call.bind(Number.prototype.toString),
      _618: (d, digits) => d.toFixed(digits),
      _621: (d, precision) => d.toPrecision(precision),
      _656: (x0,x1) => { x0.onerror = x1 },
      _658: (x0,x1) => { x0.onload = x1 },
      _675: x0 => x0.status,
      _680: x0 => x0.responseText,
      _723: (x0,x1) => { x0.title = x1 },
      _744: (x0,x1) => { x0.innerText = x1 },
      _752: x0 => x0.offsetWidth,
      _753: x0 => x0.offsetHeight,
      _754: x0 => x0.style,
      _951: x0 => x0.dataset,
      _959: (x0,x1,x2) => { x0[x1] = x2 },
      _1007: x0 => x0.content,
      _1111: (x0,x1) => { x0.target = x1 },
      _1138: (x0,x1) => { x0.href = x1 },
      _1184: (x0,x1) => { x0.alt = x1 },
      _1186: (x0,x1) => { x0.src = x1 },
      _1210: (x0,x1) => { x0.loading = x1 },
      _1231: (x0,x1) => { x0.src = x1 },
      _1238: (x0,x1) => { x0.allow = x1 },
      _1360: (x0,x1) => { x0.src = x1 },
      _1368: (x0,x1) => { x0.preload = x1 },
      _1372: x0 => x0.currentTime,
      _1373: (x0,x1) => { x0.currentTime = x1 },
      _1374: x0 => x0.duration,
      _1375: x0 => x0.paused,
      _1390: (x0,x1) => { x0.controls = x1 },
      _1664: x0 => x0.elements,
      _1668: (x0,x1) => { x0.htmlFor = x1 },
      _1687: x0 => x0.checked,
      _1688: (x0,x1) => { x0.checked = x1 },
      _1716: (x0,x1) => { x0.min = x1 },
      _1721: x0 => x0.name,
      _1722: (x0,x1) => { x0.name = x1 },
      _1726: (x0,x1) => { x0.placeholder = x1 },
      _1730: (x0,x1) => { x0.required = x1 },
      _1736: (x0,x1) => { x0.step = x1 },
      _1737: x0 => x0.type,
      _1738: (x0,x1) => { x0.type = x1 },
      _1741: x0 => x0.value,
      _1742: (x0,x1) => { x0.value = x1 },
      _1753: x0 => x0.selectionStart,
      _1776: (x0,x1) => { x0.disabled = x1 },
      _1791: (x0,x1) => { x0.type = x1 },
      _1831: x0 => x0.value,
      _1875: x0 => x0.name,
      _1876: (x0,x1) => { x0.name = x1 },
      _1878: (x0,x1) => { x0.placeholder = x1 },
      _1882: (x0,x1) => { x0.required = x1 },
      _1884: (x0,x1) => { x0.rows = x1 },
      _1890: x0 => x0.value,
      _2013: x0 => x0.content,
      _2033: x0 => x0.width,
      _2034: (x0,x1) => { x0.width = x1 },
      _2035: x0 => x0.height,
      _2036: (x0,x1) => { x0.height = x1 },
      _2090: (x0,x1) => { x0.strokeStyle = x1 },
      _2092: (x0,x1) => { x0.fillStyle = x1 },
      _2104: (x0,x1) => { x0.lineWidth = x1 },
      _2106: (x0,x1) => { x0.lineCap = x1 },
      _2444: () => globalThis.window,
      _2480: x0 => x0.document,
      _2483: x0 => x0.location,
      _2484: x0 => x0.history,
      _2518: x0 => x0.devicePixelRatio,
      _2766: x0 => x0.localStorage,
      _2774: x0 => x0.href,
      _2775: (x0,x1) => { x0.href = x1 },
      _2781: x0 => x0.hostname,
      _2785: x0 => x0.pathname,
      _2789: x0 => x0.hash,
      _2941: x0 => x0.data,
      _2988: (x0,x1) => { x0.onmessage = x1 },
      _3313: x0 => x0.readyState,
      _3322: x0 => x0.protocol,
      _3326: (x0,x1) => { x0.binaryType = x1 },
      _3329: x0 => x0.code,
      _3330: x0 => x0.reason,
      _4998: x0 => x0.target,
      _5047: x0 => x0.length,
      _5049: x0 => x0.length,
      _5088: x0 => x0.isConnected,
      _5090: x0 => x0.parentNode,
      _5093: x0 => x0.firstChild,
      _5100: (x0,x1) => { x0.textContent = x1 },
      _5104: () => globalThis.document,
      _5161: x0 => x0.documentElement,
      _5173: x0 => x0.referrer,
      _5177: x0 => x0.readyState,
      _5179: (x0,x1) => { x0.title = x1 },
      _5182: x0 => x0.body,
      _5184: x0 => x0.head,
      _5511: (x0,x1) => { x0.id = x1 },
      _5513: (x0,x1) => { x0.className = x1 },
      _5514: x0 => x0.classList,
      _5528: x0 => x0.clientWidth,
      _5529: x0 => x0.clientHeight,
      _5534: x0 => x0.innerHTML,
      _5535: (x0,x1) => { x0.innerHTML = x1 },
      _5538: x0 => x0.children,
      _5540: x0 => x0.lastElementChild,
      _5841: x0 => x0.clientX,
      _5940: x0 => x0.key,
      _9589: (x0,x1) => { x0.alignItems = x1 },
      _9635: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9637: (x0,x1) => { x0.background = x1 },
      _9645: (x0,x1) => { x0.backgroundColor = x1 },
      _9647: (x0,x1) => { x0.backgroundImage = x1 },
      _9651: (x0,x1) => { x0.backgroundPosition = x1 },
      _9663: (x0,x1) => { x0.backgroundSize = x1 },
      _9691: (x0,x1) => { x0.border = x1 },
      _9721: (x0,x1) => { x0.borderBottom = x1 },
      _9807: (x0,x1) => { x0.borderRadius = x1 },
      _9843: (x0,x1) => { x0.bottom = x1 },
      _9847: (x0,x1) => { x0.boxShadow = x1 },
      _9859: (x0,x1) => { x0.boxSizing = x1 },
      _9887: (x0,x1) => { x0.color = x1 },
      _9959: (x0,x1) => { x0.cursor = x1 },
      _9969: (x0,x1) => { x0.display = x1 },
      _10001: (x0,x1) => { x0.flex = x1 },
      _10005: (x0,x1) => { x0.flexDirection = x1 },
      _10009: (x0,x1) => { x0.flexGrow = x1 },
      _10013: (x0,x1) => { x0.flexWrap = x1 },
      _10033: (x0,x1) => { x0.fontFamily = x1 },
      _10045: (x0,x1) => { x0.fontSize = x1 },
      _10081: (x0,x1) => { x0.fontWeight = x1 },
      _10091: (x0,x1) => { x0.gap = x1 },
      _10127: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10132: x0 => x0.height,
      _10133: (x0,x1) => { x0.height = x1 },
      _10165: (x0,x1) => { x0.inset = x1 },
      _10183: (x0,x1) => { x0.justifyContent = x1 },
      _10189: (x0,x1) => { x0.left = x1 },
      _10191: (x0,x1) => { x0.letterSpacing = x1 },
      _10201: (x0,x1) => { x0.lineHeight = x1 },
      _10211: (x0,x1) => { x0.listStyle = x1 },
      _10219: (x0,x1) => { x0.margin = x1 },
      _10227: (x0,x1) => { x0.marginBottom = x1 },
      _10237: (x0,x1) => { x0.marginLeft = x1 },
      _10239: (x0,x1) => { x0.marginRight = x1 },
      _10241: (x0,x1) => { x0.marginTop = x1 },
      _10305: (x0,x1) => { x0.maxWidth = x1 },
      _10309: (x0,x1) => { x0.minHeight = x1 },
      _10315: (x0,x1) => { x0.minWidth = x1 },
      _10327: (x0,x1) => { x0.objectFit = x1 },
      _10361: (x0,x1) => { x0.overflow = x1 },
      _10409: (x0,x1) => { x0.padding = x1 },
      _10417: (x0,x1) => { x0.paddingBottom = x1 },
      _10429: (x0,x1) => { x0.paddingTop = x1 },
      _10447: (x0,x1) => { x0.perspective = x1 },
      _10449: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10457: (x0,x1) => { x0.pointerEvents = x1 },
      _10459: (x0,x1) => { x0.position = x1 },
      _10489: (x0,x1) => { x0.right = x1 },
      _10669: (x0,x1) => { x0.textAlign = x1 },
      _10685: (x0,x1) => { x0.textDecoration = x1 },
      _10751: (x0,x1) => { x0.top = x1 },
      _10755: (x0,x1) => { x0.transform = x1 },
      _10759: (x0,x1) => { x0.transformOrigin = x1 },
      _10761: (x0,x1) => { x0.transformStyle = x1 },
      _10763: (x0,x1) => { x0.transition = x1 },
      _10779: (x0,x1) => { x0.userSelect = x1 },
      _10823: (x0,x1) => { x0.width = x1 },
      _10851: (x0,x1) => { x0.zIndex = x1 },
      _11531: x0 => x0.left,
      _11538: x0 => x0.width,
      _11540: x0 => x0.height,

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
