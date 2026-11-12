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
      _271: (x0,x1) => x0.append(x1),
      _272: x0 => x0.remove(),
      _274: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _277: (x0,x1) => x0.querySelectorAll(x1),
      _278: (x0,x1) => x0.item(x1),
      _279: (x0,x1) => x0.confirm(x1),
      _292: (x0,x1) => x0.getItem(x1),
      _293: (x0,x1,x2) => x0.setItem(x1,x2),
      _294: (x0,x1) => x0.getContext(x1),
      _295: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _296: x0 => x0.beginPath(),
      _297: (x0,x1,x2,x3,x4,x5) => x0.arc(x1,x2,x3,x4,x5),
      _298: x0 => x0.fill(),
      _299: (x0,x1,x2,x3,x4) => x0.strokeRect(x1,x2,x3,x4),
      _300: (x0,x1,x2,x3) => x0.fillText(x1,x2,x3),
      _301: x0 => x0.stroke(),
      _302: (x0,x1) => x0.createTextNode(x1),
      _303: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _304: (x0,x1,x2) => x0.moveTo(x1,x2),
      _305: (x0,x1,x2) => x0.lineTo(x1,x2),
      _306: x0 => x0.closePath(),
      _307: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _308: x0 => x0.reset(),
      _313: (x0,x1) => x0.getAttribute(x1),
      _314: (x0,x1) => x0.contains(x1),
      _316: (x0,x1) => x0.item(x1),
      _318: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _327: (x0,x1) => x0.namedItem(x1),
      _347: (x0,x1) => x0.dispatchEvent(x1),
      _357: (x0,x1,x2) => x0.prompt(x1,x2),
      _363: (x0,x1) => x0.alert(x1),
      _368: (x0,x1) => x0.item(x1),
      _379: (x0,x1) => x0.getElementById(x1),
      _383: x0 => x0.click(),
      _397: x0 => new BroadcastChannel(x0),
      _399: (x0,x1) => x0.postMessage(x1),
      _401: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._401(f,arguments.length,x0) }),
      _402: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._402(f,arguments.length,x0) }),
      _403: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._403(f,arguments.length,x0) }),
      _404: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._404(f,arguments.length,x0) }),
      _405: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._405(f,arguments.length,x0) }),
      _406: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._406(f,arguments.length,x0) }),
      _407: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._407(f,arguments.length,x0) }),
      _408: (x0,x1,x2) => x0.setProperty(x1,x2),
      _409: (x0,x1) => x0.add(x1),
      _410: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._410(f,arguments.length,x0) }),
      _411: (x0,x1) => x0.querySelector(x1),
      _412: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _413: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._413(f,arguments.length,x0) }),
      _414: (x0,x1) => x0.closest(x1),
      _415: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._415(f,arguments.length,x0) }),
      _416: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._416(f,arguments.length,x0) }),
      _417: (x0,x1,x2) => x0.toggle(x1,x2),
      _418: x0 => x0.disconnect(),
      _419: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._419(f,arguments.length,x0,x1) }),
      _420: x0 => new MutationObserver(x0),
      _421: () => ({}),
      _422: (x0,x1,x2) => x0.observe(x1,x2),
      _423: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._423(f,arguments.length,x0) }),
      _424: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._424(f,arguments.length,x0) }),
      _425: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._425(f,arguments.length,x0) }),
      _426: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._426(f,arguments.length,x0) }),
      _427: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._427(f,arguments.length,x0) }),
      _428: x0 => x0.now(),
      _429: (x0,x1,x2,x3,x4,x5,x6) => x0.setTransform(x1,x2,x3,x4,x5,x6),
      _430: (x0,x1,x2,x3,x4) => x0.createLinearGradient(x1,x2,x3,x4),
      _431: (x0,x1,x2) => x0.addColorStop(x1,x2),
      _432: (x0,x1,x2,x3,x4,x5,x6) => x0.createRadialGradient(x1,x2,x3,x4,x5,x6),
      _433: (x0,x1,x2,x3,x4,x5,x6,x7) => x0.ellipse(x1,x2,x3,x4,x5,x6,x7),
      _434: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._434(f,arguments.length,x0) }),
      _435: (x0,x1) => x0.requestAnimationFrame(x1),
      _436: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._436(f,arguments.length,x0) }),
      _437: (x0,x1) => x0.cancelAnimationFrame(x1),
      _438: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._438(f,arguments.length,x0) }),
      _439: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._439(f,arguments.length,x0) }),
      _440: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._440(f,arguments.length,x0) }),
      _441: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._441(f,arguments.length,x0) }),
      _442: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._442(f,arguments.length,x0) }),
      _443: (x0,x1) => x0.removeAttribute(x1),
      _444: (x0,x1) => x0.toggle(x1),
      _445: x0 => x0.save(),
      _446: x0 => x0.clip(),
      _447: x0 => x0.restore(),
      _448: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _449: (x0,x1,x2,x3,x4,x5) => x0.roundRect(x1,x2,x3,x4,x5),
      _450: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._450(f,arguments.length,x0) }),
      _451: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._451(f,arguments.length,x0) }),
      _452: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._452(f,arguments.length,x0) }),
      _453: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._453(f,arguments.length,x0) }),
      _454: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._454(f,arguments.length,x0) }),
      _455: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._455(f,arguments.length,x0) }),
      _456: x0 => x0.getBoundingClientRect(),
      _457: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._457(f,arguments.length,x0) }),
      _458: (x0,x1) => x0.setPointerCapture(x1),
      _459: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._459(f,arguments.length,x0) }),
      _460: (x0,x1) => x0.hasPointerCapture(x1),
      _461: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._461(f,arguments.length,x0) }),
      _462: (x0,x1) => x0.remove(x1),
      _463: (x0,x1) => x0.setLineDash(x1),
      _464: (x0,x1,x2) => x0.translate(x1,x2),
      _465: (x0,x1) => x0.rotate(x1),
      _466: (x0,x1,x2,x3,x4,x5,x6) => x0.bezierCurveTo(x1,x2,x3,x4,x5,x6),
      _467: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._467(f,arguments.length,x0) }),
      _468: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._468(f,arguments.length,x0) }),
      _469: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._469(f,arguments.length,x0) }),
      _470: (x0,x1) => x0.contains(x1),
      _471: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._471(f,arguments.length,x0) }),
      _472: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._472(f,arguments.length,x0) }),
      _473: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._473(f,arguments.length,x0) }),
      _474: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._474(f,arguments.length,x0) }),
      _475: x0 => x0.focus(),
      _476: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _477: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._477(f,arguments.length,x0) }),
      _478: (x0,x1) => x0.querySelectorAll(x1),
      _479: (x0,x1) => x0.hasAttribute(x1),
      _480: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._480(f,arguments.length,x0) }),
      _481: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._481(f,arguments.length,x0) }),
      _482: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _483: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._483(f,arguments.length,x0) }),
      _484: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._484(f,arguments.length,x0) }),
      _485: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._485(f,arguments.length,x0) }),
      _486: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._486(f,arguments.length,x0) }),
      _487: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._487(f,arguments.length,x0) }),
      _488: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._488(f,arguments.length,x0) }),
      _489: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._489(f,arguments.length,x0) }),
      _490: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._490(f,arguments.length,x0) }),
      _491: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._491(f,arguments.length,x0) }),
      _492: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._492(f,arguments.length,x0) }),
      _493: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._493(f,arguments.length,x0) }),
      _494: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._494(f,arguments.length,x0) }),
      _495: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._495(f,arguments.length,x0) }),
      _496: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._496(f,arguments.length,x0) }),
      _497: (module,f) => finalizeWrapper(f, function() { return module.exports._497(f,arguments.length) }),
      _498: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _499: (module,f) => finalizeWrapper(f, function() { return module.exports._499(f,arguments.length) }),
      _500: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._500(f,arguments.length,x0) }),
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
      _514: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._514(f,arguments.length,x0) }),
      _515: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._515(f,arguments.length,x0) }),
      _516: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._516(f,arguments.length,x0) }),
      _517: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._517(f,arguments.length,x0) }),
      _518: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._518(f,arguments.length,x0) }),
      _519: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._519(f,arguments.length,x0) }),
      _520: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._520(f,arguments.length,x0) }),
      _521: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._521(f,arguments.length,x0) }),
      _522: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._522(f,arguments.length,x0) }),
      _523: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._523(f,arguments.length,x0) }),
      _524: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._524(f,arguments.length,x0) }),
      _525: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._525(f,arguments.length,x0) }),
      _526: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._526(f,arguments.length,x0) }),
      _527: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._527(f,arguments.length,x0) }),
      _528: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._528(f,arguments.length,x0) }),
      _529: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._529(f,arguments.length,x0) }),
      _530: (x0,x1) => ({method: x0,headers: x1}),
      _531: (x0,x1,x2) => x0.fetch(x1,x2),
      _532: x0 => x0.blob(),
      _533: x0 => globalThis.URL.createObjectURL(x0),
      _534: x0 => globalThis.URL.revokeObjectURL(x0),
      _535: (x0,x1) => x0.removeItem(x1),
      _536: x0 => x0.reload(),
      _537: x0 => x0.print(),
      _538: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._538(f,arguments.length,x0) }),
      _539: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._539(f,arguments.length,x0) }),
      _540: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._540(f,arguments.length,x0) }),
      _541: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._541(f,arguments.length,x0) }),
      _542: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._542(f,arguments.length,x0) }),
      _543: (x0,x1,x2) => x0.scale(x1,x2),
      _544: (x0,x1) => x0.getComputedStyle(x1),
      _545: (x0,x1) => x0.getPropertyValue(x1),
      _546: x0 => x0.play(),
      _547: x0 => x0.pause(),
      _548: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._548(f,arguments.length,x0) }),
      _549: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._549(f,arguments.length,x0) }),
      _550: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._550(f,arguments.length,x0) }),
      _551: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._551(f,arguments.length,x0) }),
      _552: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._552(f,arguments.length,x0) }),
      _553: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._553(f,arguments.length,x0) }),
      _554: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._554(f,arguments.length,x0) }),
      _555: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._555(f,arguments.length,x0) }),
      _556: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._556(f,arguments.length,x0) }),
      _557: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _558: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._558(f,arguments.length,x0) }),
      _559: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._559(f,arguments.length,x0) }),
      _560: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._560(f,arguments.length,x0) }),
      _561: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._561(f,arguments.length,x0) }),
      _562: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._562(f,arguments.length,x0) }),
      _563: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._563(f,arguments.length,x0) }),
      _564: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._564(f,arguments.length,x0) }),
      _565: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._565(f,arguments.length,x0) }),
      _566: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._566(f,arguments.length,x0) }),
      _567: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._567(f,arguments.length,x0) }),
      _568: (x0,x1) => x0.removeProperty(x1),
      _569: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._569(f,arguments.length,x0) }),
      _570: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._570(f,arguments.length,x0) }),
      _571: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._571(f,arguments.length,x0) }),
      _572: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._572(f,arguments.length,x0) }),
      _573: x0 => x0.scrollIntoView(),
      _574: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._574(f,arguments.length,x0) }),
      _575: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._575(f,arguments.length,x0) }),
      _576: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._576(f,arguments.length,x0) }),
      _577: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._577(f,arguments.length,x0) }),
      _578: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._578(f,arguments.length,x0) }),
      _579: x0 => ({once: x0}),
      _580: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._580(f,arguments.length,x0) }),
      _581: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._581(f,arguments.length,x0) }),
      _582: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._582(f,arguments.length,x0) }),
      _583: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._583(f,arguments.length,x0) }),
      _584: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._584(f,arguments.length,x0) }),
      _585: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._585(f,arguments.length,x0) }),
      _586: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._586(f,arguments.length,x0) }),
      _587: x0 => new CustomEvent(x0),
      _588: (x0,x1,x2) => x0.open(x1,x2),
      _589: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._589(f,arguments.length,x0) }),
      _590: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._590(f,arguments.length,x0) }),
      _591: () => new FormData(),
      _592: (x0,x1,x2) => x0.append(x1,x2),
      _593: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._593(f,arguments.length,x0) }),
      _594: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._594(f,arguments.length,x0) }),
      _598: o => o instanceof Array,
      _608: a => a.length,
      _610: (a, i) => a[i],
      _613: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _616: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _617: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _618: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _619: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _620: o => o instanceof Uint8ClampedArray,
      _621: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _622: o => o instanceof Uint16Array,
      _623: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _624: o => o instanceof Int16Array,
      _625: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _626: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _627: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _628: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _629: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _632: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _633: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _634: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _635: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _636: (a, i) => a.push(i),
      _637: (t, s) => t.set(s),
      _639: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _641: o => o.buffer,
      _642: o => o.byteOffset,
      _643: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _644: (b, o) => new DataView(b, o),
      _645: (b, o, l) => new DataView(b, o, l),
      _646: Function.prototype.call.bind(DataView.prototype.getUint8),
      _647: Function.prototype.call.bind(DataView.prototype.setUint8),
      _648: Function.prototype.call.bind(DataView.prototype.getInt8),
      _649: Function.prototype.call.bind(DataView.prototype.setInt8),
      _650: Function.prototype.call.bind(DataView.prototype.getUint16),
      _651: Function.prototype.call.bind(DataView.prototype.setUint16),
      _652: Function.prototype.call.bind(DataView.prototype.getInt16),
      _653: Function.prototype.call.bind(DataView.prototype.setInt16),
      _654: Function.prototype.call.bind(DataView.prototype.getUint32),
      _655: Function.prototype.call.bind(DataView.prototype.setUint32),
      _656: Function.prototype.call.bind(DataView.prototype.getInt32),
      _657: Function.prototype.call.bind(DataView.prototype.setInt32),
      _662: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _663: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _664: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _665: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _666: Function.prototype.call.bind(Number.prototype.toString),
      _667: Function.prototype.call.bind(BigInt.prototype.toString),
      _668: Function.prototype.call.bind(Number.prototype.toString),
      _669: (d, digits) => d.toFixed(digits),
      _672: (d, precision) => d.toPrecision(precision),
      _707: (x0,x1) => { x0.onerror = x1 },
      _709: (x0,x1) => { x0.onload = x1 },
      _726: x0 => x0.status,
      _731: x0 => x0.responseText,
      _774: (x0,x1) => { x0.title = x1 },
      _795: (x0,x1) => { x0.innerText = x1 },
      _803: x0 => x0.offsetWidth,
      _804: x0 => x0.offsetHeight,
      _805: x0 => x0.style,
      _946: (x0,x1) => { x0.onwheel = x1 },
      _968: (x0,x1) => { x0.onpointerdown = x1 },
      _970: (x0,x1) => { x0.onpointermove = x1 },
      _1002: x0 => x0.dataset,
      _1008: (x0,x1) => { x0.tabIndex = x1 },
      _1010: (x0,x1,x2) => { x0[x1] = x2 },
      _1058: x0 => x0.content,
      _1162: (x0,x1) => { x0.target = x1 },
      _1164: (x0,x1) => { x0.download = x1 },
      _1168: (x0,x1) => { x0.rel = x1 },
      _1189: (x0,x1) => { x0.href = x1 },
      _1235: (x0,x1) => { x0.alt = x1 },
      _1237: (x0,x1) => { x0.src = x1 },
      _1261: (x0,x1) => { x0.loading = x1 },
      _1282: (x0,x1) => { x0.src = x1 },
      _1289: (x0,x1) => { x0.allow = x1 },
      _1411: (x0,x1) => { x0.src = x1 },
      _1419: (x0,x1) => { x0.preload = x1 },
      _1423: x0 => x0.currentTime,
      _1424: (x0,x1) => { x0.currentTime = x1 },
      _1425: x0 => x0.duration,
      _1426: x0 => x0.paused,
      _1441: (x0,x1) => { x0.controls = x1 },
      _1715: x0 => x0.elements,
      _1719: (x0,x1) => { x0.htmlFor = x1 },
      _1735: (x0,x1) => { x0.autocomplete = x1 },
      _1738: x0 => x0.checked,
      _1739: (x0,x1) => { x0.checked = x1 },
      _1745: x0 => x0.files,
      _1765: (x0,x1) => { x0.maxLength = x1 },
      _1767: (x0,x1) => { x0.min = x1 },
      _1772: x0 => x0.name,
      _1773: (x0,x1) => { x0.name = x1 },
      _1777: (x0,x1) => { x0.placeholder = x1 },
      _1781: (x0,x1) => { x0.required = x1 },
      _1787: (x0,x1) => { x0.step = x1 },
      _1788: x0 => x0.type,
      _1789: (x0,x1) => { x0.type = x1 },
      _1792: x0 => x0.value,
      _1793: (x0,x1) => { x0.value = x1 },
      _1804: x0 => x0.selectionStart,
      _1827: (x0,x1) => { x0.disabled = x1 },
      _1842: (x0,x1) => { x0.type = x1 },
      _1882: x0 => x0.value,
      _1901: (x0,x1) => { x0.selected = x1 },
      _1903: (x0,x1) => { x0.value = x1 },
      _1926: x0 => x0.name,
      _1927: (x0,x1) => { x0.name = x1 },
      _1929: (x0,x1) => { x0.placeholder = x1 },
      _1933: (x0,x1) => { x0.required = x1 },
      _1935: (x0,x1) => { x0.rows = x1 },
      _1941: x0 => x0.value,
      _2064: x0 => x0.content,
      _2084: x0 => x0.width,
      _2085: (x0,x1) => { x0.width = x1 },
      _2086: x0 => x0.height,
      _2087: (x0,x1) => { x0.height = x1 },
      _2133: (x0,x1) => { x0.strokeStyle = x1 },
      _2135: (x0,x1) => { x0.fillStyle = x1 },
      _2147: (x0,x1) => { x0.lineWidth = x1 },
      _2149: (x0,x1) => { x0.lineCap = x1 },
      _2157: (x0,x1) => { x0.font = x1 },
      _2159: (x0,x1) => { x0.textAlign = x1 },
      _2161: (x0,x1) => { x0.textBaseline = x1 },
      _2486: () => globalThis.window,
      _2520: x0 => x0.document,
      _2523: x0 => x0.location,
      _2524: x0 => x0.history,
      _2551: x0 => x0.scrollY,
      _2558: x0 => x0.devicePixelRatio,
      _2801: x0 => x0.performance,
      _2806: x0 => x0.localStorage,
      _2813: x0 => x0.href,
      _2814: (x0,x1) => { x0.href = x1 },
      _2820: x0 => x0.hostname,
      _2824: x0 => x0.pathname,
      _2828: x0 => x0.hash,
      _2980: x0 => x0.data,
      _3027: (x0,x1) => { x0.onmessage = x1 },
      _3352: x0 => x0.readyState,
      _3361: x0 => x0.protocol,
      _3365: (x0,x1) => { x0.binaryType = x1 },
      _3368: x0 => x0.code,
      _3369: x0 => x0.reason,
      _5036: x0 => x0.type,
      _5037: x0 => x0.target,
      _5086: x0 => x0.length,
      _5088: x0 => x0.length,
      _5092: (x0,x1) => { x0.childList = x1 },
      _5098: (x0,x1) => { x0.subtree = x1 },
      _5124: x0 => x0.nodeType,
      _5127: x0 => x0.isConnected,
      _5129: x0 => x0.parentNode,
      _5131: x0 => x0.childNodes,
      _5132: x0 => x0.firstChild,
      _5139: (x0,x1) => { x0.textContent = x1 },
      _5143: () => globalThis.document,
      _5200: x0 => x0.documentElement,
      _5202: x0 => x0.scrollingElement,
      _5212: x0 => x0.referrer,
      _5216: x0 => x0.readyState,
      _5218: (x0,x1) => { x0.title = x1 },
      _5221: x0 => x0.body,
      _5223: x0 => x0.head,
      _5545: x0 => x0.tagName,
      _5547: (x0,x1) => { x0.id = x1 },
      _5549: (x0,x1) => { x0.className = x1 },
      _5550: x0 => x0.classList,
      _5557: (x0,x1) => { x0.scrollTop = x1 },
      _5564: x0 => x0.clientWidth,
      _5565: x0 => x0.clientHeight,
      _5570: x0 => x0.innerHTML,
      _5571: (x0,x1) => { x0.innerHTML = x1 },
      _5574: x0 => x0.children,
      _5576: x0 => x0.lastElementChild,
      _5876: x0 => x0.clientX,
      _5877: x0 => x0.clientY,
      _5943: x0 => x0.deltaY,
      _5975: x0 => x0.key,
      _5976: x0 => x0.code,
      _6111: x0 => x0.pointerId,
      _7088: x0 => x0.length,
      _7596: x0 => x0.ok,
      _9614: (x0,x1) => { x0.cssText = x1 },
      _9622: (x0,x1) => { x0.alignItems = x1 },
      _9668: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9670: (x0,x1) => { x0.background = x1 },
      _9678: (x0,x1) => { x0.backgroundColor = x1 },
      _9680: (x0,x1) => { x0.backgroundImage = x1 },
      _9684: (x0,x1) => { x0.backgroundPosition = x1 },
      _9696: (x0,x1) => { x0.backgroundSize = x1 },
      _9724: (x0,x1) => { x0.border = x1 },
      _9754: (x0,x1) => { x0.borderBottom = x1 },
      _9840: (x0,x1) => { x0.borderRadius = x1 },
      _9876: (x0,x1) => { x0.bottom = x1 },
      _9880: (x0,x1) => { x0.boxShadow = x1 },
      _9892: (x0,x1) => { x0.boxSizing = x1 },
      _9920: (x0,x1) => { x0.color = x1 },
      _9992: (x0,x1) => { x0.cursor = x1 },
      _10002: (x0,x1) => { x0.display = x1 },
      _10034: (x0,x1) => { x0.flex = x1 },
      _10038: (x0,x1) => { x0.flexDirection = x1 },
      _10042: (x0,x1) => { x0.flexGrow = x1 },
      _10046: (x0,x1) => { x0.flexWrap = x1 },
      _10066: (x0,x1) => { x0.fontFamily = x1 },
      _10078: (x0,x1) => { x0.fontSize = x1 },
      _10114: (x0,x1) => { x0.fontWeight = x1 },
      _10124: (x0,x1) => { x0.gap = x1 },
      _10160: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10165: x0 => x0.height,
      _10166: (x0,x1) => { x0.height = x1 },
      _10198: (x0,x1) => { x0.inset = x1 },
      _10216: (x0,x1) => { x0.justifyContent = x1 },
      _10222: (x0,x1) => { x0.left = x1 },
      _10224: (x0,x1) => { x0.letterSpacing = x1 },
      _10234: (x0,x1) => { x0.lineHeight = x1 },
      _10244: (x0,x1) => { x0.listStyle = x1 },
      _10252: (x0,x1) => { x0.margin = x1 },
      _10260: (x0,x1) => { x0.marginBottom = x1 },
      _10270: (x0,x1) => { x0.marginLeft = x1 },
      _10272: (x0,x1) => { x0.marginRight = x1 },
      _10274: (x0,x1) => { x0.marginTop = x1 },
      _10338: (x0,x1) => { x0.maxWidth = x1 },
      _10342: (x0,x1) => { x0.minHeight = x1 },
      _10348: (x0,x1) => { x0.minWidth = x1 },
      _10360: (x0,x1) => { x0.objectFit = x1 },
      _10378: (x0,x1) => { x0.opacity = x1 },
      _10394: (x0,x1) => { x0.overflow = x1 },
      _10442: (x0,x1) => { x0.padding = x1 },
      _10450: (x0,x1) => { x0.paddingBottom = x1 },
      _10462: (x0,x1) => { x0.paddingTop = x1 },
      _10480: (x0,x1) => { x0.perspective = x1 },
      _10482: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10490: (x0,x1) => { x0.pointerEvents = x1 },
      _10492: (x0,x1) => { x0.position = x1 },
      _10522: (x0,x1) => { x0.right = x1 },
      _10702: (x0,x1) => { x0.textAlign = x1 },
      _10718: (x0,x1) => { x0.textDecoration = x1 },
      _10784: (x0,x1) => { x0.top = x1 },
      _10788: (x0,x1) => { x0.transform = x1 },
      _10792: (x0,x1) => { x0.transformOrigin = x1 },
      _10794: (x0,x1) => { x0.transformStyle = x1 },
      _10796: (x0,x1) => { x0.transition = x1 },
      _10812: (x0,x1) => { x0.userSelect = x1 },
      _10856: (x0,x1) => { x0.width = x1 },
      _10884: (x0,x1) => { x0.zIndex = x1 },
      _11224: x0 => x0.name,
      _11559: x0 => x0.top,
      _11562: x0 => x0.left,
      _11569: x0 => x0.width,
      _11571: x0 => x0.height,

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
