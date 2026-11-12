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
      _284: (x0,x1) => x0.getItem(x1),
      _285: (x0,x1,x2) => x0.setItem(x1,x2),
      _286: (x0,x1) => x0.getContext(x1),
      _287: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _288: x0 => x0.beginPath(),
      _289: (x0,x1,x2,x3,x4,x5) => x0.arc(x1,x2,x3,x4,x5),
      _290: x0 => x0.fill(),
      _291: (x0,x1,x2,x3,x4) => x0.strokeRect(x1,x2,x3,x4),
      _292: (x0,x1,x2,x3) => x0.fillText(x1,x2,x3),
      _293: x0 => x0.stroke(),
      _294: (x0,x1) => x0.createTextNode(x1),
      _295: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _296: (x0,x1,x2) => x0.moveTo(x1,x2),
      _297: (x0,x1,x2) => x0.lineTo(x1,x2),
      _298: x0 => x0.closePath(),
      _299: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _300: x0 => x0.reset(),
      _305: (x0,x1) => x0.getAttribute(x1),
      _306: (x0,x1) => x0.contains(x1),
      _308: (x0,x1) => x0.item(x1),
      _310: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _319: (x0,x1) => x0.namedItem(x1),
      _339: (x0,x1) => x0.dispatchEvent(x1),
      _349: (x0,x1,x2) => x0.prompt(x1,x2),
      _355: (x0,x1) => x0.alert(x1),
      _360: (x0,x1) => x0.item(x1),
      _371: (x0,x1) => x0.getElementById(x1),
      _389: x0 => new BroadcastChannel(x0),
      _391: (x0,x1) => x0.postMessage(x1),
      _393: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._393(f,arguments.length,x0) }),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._395(f,arguments.length,x0) }),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
      _397: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._397(f,arguments.length,x0) }),
      _398: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._398(f,arguments.length,x0) }),
      _399: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._399(f,arguments.length,x0) }),
      _400: (x0,x1,x2) => x0.setProperty(x1,x2),
      _401: (x0,x1) => x0.add(x1),
      _402: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._402(f,arguments.length,x0) }),
      _403: (x0,x1) => x0.querySelector(x1),
      _404: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _405: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._405(f,arguments.length,x0) }),
      _406: (x0,x1) => x0.closest(x1),
      _407: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._407(f,arguments.length,x0) }),
      _408: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._408(f,arguments.length,x0) }),
      _409: (x0,x1,x2) => x0.toggle(x1,x2),
      _410: x0 => x0.disconnect(),
      _411: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._411(f,arguments.length,x0,x1) }),
      _412: x0 => new MutationObserver(x0),
      _413: () => ({}),
      _414: (x0,x1,x2) => x0.observe(x1,x2),
      _415: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._415(f,arguments.length,x0) }),
      _416: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._416(f,arguments.length,x0) }),
      _417: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._417(f,arguments.length,x0) }),
      _418: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._418(f,arguments.length,x0) }),
      _419: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._419(f,arguments.length,x0) }),
      _420: x0 => x0.now(),
      _421: (x0,x1,x2,x3,x4,x5,x6) => x0.setTransform(x1,x2,x3,x4,x5,x6),
      _422: (x0,x1,x2,x3,x4) => x0.createLinearGradient(x1,x2,x3,x4),
      _423: (x0,x1,x2) => x0.addColorStop(x1,x2),
      _424: (x0,x1,x2,x3,x4,x5,x6) => x0.createRadialGradient(x1,x2,x3,x4,x5,x6),
      _425: (x0,x1,x2,x3,x4,x5,x6,x7) => x0.ellipse(x1,x2,x3,x4,x5,x6,x7),
      _426: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._426(f,arguments.length,x0) }),
      _427: (x0,x1) => x0.requestAnimationFrame(x1),
      _428: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._428(f,arguments.length,x0) }),
      _429: (x0,x1) => x0.cancelAnimationFrame(x1),
      _430: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._430(f,arguments.length,x0) }),
      _431: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._431(f,arguments.length,x0) }),
      _432: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._432(f,arguments.length,x0) }),
      _433: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._433(f,arguments.length,x0) }),
      _434: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._434(f,arguments.length,x0) }),
      _435: (x0,x1) => x0.removeAttribute(x1),
      _436: (x0,x1) => x0.toggle(x1),
      _437: x0 => x0.save(),
      _438: x0 => x0.clip(),
      _439: x0 => x0.restore(),
      _440: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _441: (x0,x1,x2,x3,x4,x5) => x0.roundRect(x1,x2,x3,x4,x5),
      _442: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._442(f,arguments.length,x0) }),
      _443: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._443(f,arguments.length,x0) }),
      _444: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._444(f,arguments.length,x0) }),
      _445: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._445(f,arguments.length,x0) }),
      _446: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._446(f,arguments.length,x0) }),
      _447: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._447(f,arguments.length,x0) }),
      _448: x0 => x0.getBoundingClientRect(),
      _449: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._449(f,arguments.length,x0) }),
      _450: (x0,x1) => x0.setPointerCapture(x1),
      _451: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._451(f,arguments.length,x0) }),
      _452: (x0,x1) => x0.hasPointerCapture(x1),
      _453: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._453(f,arguments.length,x0) }),
      _454: (x0,x1) => x0.remove(x1),
      _455: (x0,x1) => x0.setLineDash(x1),
      _456: (x0,x1,x2) => x0.translate(x1,x2),
      _457: (x0,x1) => x0.rotate(x1),
      _458: (x0,x1,x2,x3,x4,x5,x6) => x0.bezierCurveTo(x1,x2,x3,x4,x5,x6),
      _459: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._459(f,arguments.length,x0) }),
      _460: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._460(f,arguments.length,x0) }),
      _461: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._461(f,arguments.length,x0) }),
      _462: (x0,x1) => x0.contains(x1),
      _463: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._463(f,arguments.length,x0) }),
      _464: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._464(f,arguments.length,x0) }),
      _465: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._465(f,arguments.length,x0) }),
      _466: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._466(f,arguments.length,x0) }),
      _467: x0 => x0.focus(),
      _468: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _469: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._469(f,arguments.length,x0) }),
      _470: (x0,x1) => x0.querySelectorAll(x1),
      _471: (x0,x1) => x0.hasAttribute(x1),
      _472: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._472(f,arguments.length,x0) }),
      _473: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._473(f,arguments.length,x0) }),
      _474: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _475: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._475(f,arguments.length,x0) }),
      _476: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._476(f,arguments.length,x0) }),
      _477: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._477(f,arguments.length,x0) }),
      _478: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._478(f,arguments.length,x0) }),
      _479: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._479(f,arguments.length,x0) }),
      _480: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._480(f,arguments.length,x0) }),
      _481: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._481(f,arguments.length,x0) }),
      _482: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._482(f,arguments.length,x0) }),
      _483: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._483(f,arguments.length,x0) }),
      _484: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._484(f,arguments.length,x0) }),
      _485: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._485(f,arguments.length,x0) }),
      _486: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._486(f,arguments.length,x0) }),
      _487: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._487(f,arguments.length,x0) }),
      _488: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._488(f,arguments.length,x0) }),
      _489: (module,f) => finalizeWrapper(f, function() { return module.exports._489(f,arguments.length) }),
      _490: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _491: (module,f) => finalizeWrapper(f, function() { return module.exports._491(f,arguments.length) }),
      _492: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._492(f,arguments.length,x0) }),
      _496: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._496(f,arguments.length,x0) }),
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
      _522: (x0,x1) => x0.removeItem(x1),
      _523: x0 => x0.reload(),
      _524: x0 => x0.print(),
      _525: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._525(f,arguments.length,x0) }),
      _526: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._526(f,arguments.length,x0) }),
      _527: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._527(f,arguments.length,x0) }),
      _528: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._528(f,arguments.length,x0) }),
      _529: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._529(f,arguments.length,x0) }),
      _530: (x0,x1,x2) => x0.scale(x1,x2),
      _531: (x0,x1) => x0.getComputedStyle(x1),
      _532: (x0,x1) => x0.getPropertyValue(x1),
      _533: x0 => x0.play(),
      _534: x0 => x0.pause(),
      _535: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._535(f,arguments.length,x0) }),
      _536: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._536(f,arguments.length,x0) }),
      _537: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._537(f,arguments.length,x0) }),
      _538: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._538(f,arguments.length,x0) }),
      _539: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._539(f,arguments.length,x0) }),
      _540: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._540(f,arguments.length,x0) }),
      _541: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._541(f,arguments.length,x0) }),
      _542: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._542(f,arguments.length,x0) }),
      _543: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._543(f,arguments.length,x0) }),
      _544: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _545: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._545(f,arguments.length,x0) }),
      _546: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._546(f,arguments.length,x0) }),
      _547: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._547(f,arguments.length,x0) }),
      _548: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._548(f,arguments.length,x0) }),
      _549: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._549(f,arguments.length,x0) }),
      _550: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._550(f,arguments.length,x0) }),
      _551: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._551(f,arguments.length,x0) }),
      _552: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._552(f,arguments.length,x0) }),
      _553: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._553(f,arguments.length,x0) }),
      _554: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._554(f,arguments.length,x0) }),
      _555: (x0,x1) => x0.removeProperty(x1),
      _556: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._556(f,arguments.length,x0) }),
      _557: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._557(f,arguments.length,x0) }),
      _558: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._558(f,arguments.length,x0) }),
      _559: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._559(f,arguments.length,x0) }),
      _560: x0 => x0.scrollIntoView(),
      _561: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._561(f,arguments.length,x0) }),
      _562: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._562(f,arguments.length,x0) }),
      _563: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._563(f,arguments.length,x0) }),
      _564: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._564(f,arguments.length,x0) }),
      _565: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._565(f,arguments.length,x0) }),
      _566: x0 => ({once: x0}),
      _567: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._567(f,arguments.length,x0) }),
      _568: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._568(f,arguments.length,x0) }),
      _569: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._569(f,arguments.length,x0) }),
      _570: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._570(f,arguments.length,x0) }),
      _571: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._571(f,arguments.length,x0) }),
      _572: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._572(f,arguments.length,x0) }),
      _573: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._573(f,arguments.length,x0) }),
      _574: x0 => new CustomEvent(x0),
      _575: (x0,x1,x2) => x0.open(x1,x2),
      _576: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._576(f,arguments.length,x0) }),
      _577: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._577(f,arguments.length,x0) }),
      _578: () => new FormData(),
      _579: (x0,x1,x2) => x0.append(x1,x2),
      _580: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._580(f,arguments.length,x0) }),
      _581: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._581(f,arguments.length,x0) }),
      _585: o => o instanceof Array,
      _595: a => a.length,
      _597: (a, i) => a[i],
      _600: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _603: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _604: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _605: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _606: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _607: o => o instanceof Uint8ClampedArray,
      _608: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _609: o => o instanceof Uint16Array,
      _610: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _611: o => o instanceof Int16Array,
      _612: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _613: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _614: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _615: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _616: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _619: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _620: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _621: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _622: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _623: (a, i) => a.push(i),
      _624: (t, s) => t.set(s),
      _626: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _628: o => o.buffer,
      _629: o => o.byteOffset,
      _630: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _631: (b, o) => new DataView(b, o),
      _632: (b, o, l) => new DataView(b, o, l),
      _633: Function.prototype.call.bind(DataView.prototype.getUint8),
      _634: Function.prototype.call.bind(DataView.prototype.setUint8),
      _635: Function.prototype.call.bind(DataView.prototype.getInt8),
      _636: Function.prototype.call.bind(DataView.prototype.setInt8),
      _637: Function.prototype.call.bind(DataView.prototype.getUint16),
      _638: Function.prototype.call.bind(DataView.prototype.setUint16),
      _639: Function.prototype.call.bind(DataView.prototype.getInt16),
      _640: Function.prototype.call.bind(DataView.prototype.setInt16),
      _641: Function.prototype.call.bind(DataView.prototype.getUint32),
      _642: Function.prototype.call.bind(DataView.prototype.setUint32),
      _643: Function.prototype.call.bind(DataView.prototype.getInt32),
      _644: Function.prototype.call.bind(DataView.prototype.setInt32),
      _649: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _650: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _651: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _652: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _653: Function.prototype.call.bind(Number.prototype.toString),
      _654: Function.prototype.call.bind(BigInt.prototype.toString),
      _655: Function.prototype.call.bind(Number.prototype.toString),
      _656: (d, digits) => d.toFixed(digits),
      _659: (d, precision) => d.toPrecision(precision),
      _694: (x0,x1) => { x0.onerror = x1 },
      _696: (x0,x1) => { x0.onload = x1 },
      _713: x0 => x0.status,
      _718: x0 => x0.responseText,
      _761: (x0,x1) => { x0.title = x1 },
      _782: (x0,x1) => { x0.innerText = x1 },
      _790: x0 => x0.offsetWidth,
      _791: x0 => x0.offsetHeight,
      _792: x0 => x0.style,
      _933: (x0,x1) => { x0.onwheel = x1 },
      _955: (x0,x1) => { x0.onpointerdown = x1 },
      _957: (x0,x1) => { x0.onpointermove = x1 },
      _989: x0 => x0.dataset,
      _995: (x0,x1) => { x0.tabIndex = x1 },
      _997: (x0,x1,x2) => { x0[x1] = x2 },
      _1045: x0 => x0.content,
      _1149: (x0,x1) => { x0.target = x1 },
      _1155: (x0,x1) => { x0.rel = x1 },
      _1176: (x0,x1) => { x0.href = x1 },
      _1222: (x0,x1) => { x0.alt = x1 },
      _1224: (x0,x1) => { x0.src = x1 },
      _1248: (x0,x1) => { x0.loading = x1 },
      _1269: (x0,x1) => { x0.src = x1 },
      _1276: (x0,x1) => { x0.allow = x1 },
      _1398: (x0,x1) => { x0.src = x1 },
      _1406: (x0,x1) => { x0.preload = x1 },
      _1410: x0 => x0.currentTime,
      _1411: (x0,x1) => { x0.currentTime = x1 },
      _1412: x0 => x0.duration,
      _1413: x0 => x0.paused,
      _1428: (x0,x1) => { x0.controls = x1 },
      _1702: x0 => x0.elements,
      _1706: (x0,x1) => { x0.htmlFor = x1 },
      _1722: (x0,x1) => { x0.autocomplete = x1 },
      _1725: x0 => x0.checked,
      _1726: (x0,x1) => { x0.checked = x1 },
      _1732: x0 => x0.files,
      _1752: (x0,x1) => { x0.maxLength = x1 },
      _1754: (x0,x1) => { x0.min = x1 },
      _1759: x0 => x0.name,
      _1760: (x0,x1) => { x0.name = x1 },
      _1764: (x0,x1) => { x0.placeholder = x1 },
      _1768: (x0,x1) => { x0.required = x1 },
      _1774: (x0,x1) => { x0.step = x1 },
      _1775: x0 => x0.type,
      _1776: (x0,x1) => { x0.type = x1 },
      _1779: x0 => x0.value,
      _1780: (x0,x1) => { x0.value = x1 },
      _1791: x0 => x0.selectionStart,
      _1814: (x0,x1) => { x0.disabled = x1 },
      _1829: (x0,x1) => { x0.type = x1 },
      _1869: x0 => x0.value,
      _1888: (x0,x1) => { x0.selected = x1 },
      _1890: (x0,x1) => { x0.value = x1 },
      _1913: x0 => x0.name,
      _1914: (x0,x1) => { x0.name = x1 },
      _1916: (x0,x1) => { x0.placeholder = x1 },
      _1920: (x0,x1) => { x0.required = x1 },
      _1922: (x0,x1) => { x0.rows = x1 },
      _1928: x0 => x0.value,
      _2051: x0 => x0.content,
      _2071: x0 => x0.width,
      _2072: (x0,x1) => { x0.width = x1 },
      _2073: x0 => x0.height,
      _2074: (x0,x1) => { x0.height = x1 },
      _2120: (x0,x1) => { x0.strokeStyle = x1 },
      _2122: (x0,x1) => { x0.fillStyle = x1 },
      _2134: (x0,x1) => { x0.lineWidth = x1 },
      _2136: (x0,x1) => { x0.lineCap = x1 },
      _2144: (x0,x1) => { x0.font = x1 },
      _2146: (x0,x1) => { x0.textAlign = x1 },
      _2148: (x0,x1) => { x0.textBaseline = x1 },
      _2473: () => globalThis.window,
      _2508: x0 => x0.document,
      _2511: x0 => x0.location,
      _2512: x0 => x0.history,
      _2539: x0 => x0.scrollY,
      _2546: x0 => x0.devicePixelRatio,
      _2789: x0 => x0.performance,
      _2794: x0 => x0.localStorage,
      _2801: x0 => x0.href,
      _2802: (x0,x1) => { x0.href = x1 },
      _2808: x0 => x0.hostname,
      _2812: x0 => x0.pathname,
      _2816: x0 => x0.hash,
      _2968: x0 => x0.data,
      _3015: (x0,x1) => { x0.onmessage = x1 },
      _3340: x0 => x0.readyState,
      _3349: x0 => x0.protocol,
      _3353: (x0,x1) => { x0.binaryType = x1 },
      _3356: x0 => x0.code,
      _3357: x0 => x0.reason,
      _5024: x0 => x0.type,
      _5025: x0 => x0.target,
      _5074: x0 => x0.length,
      _5076: x0 => x0.length,
      _5080: (x0,x1) => { x0.childList = x1 },
      _5086: (x0,x1) => { x0.subtree = x1 },
      _5112: x0 => x0.nodeType,
      _5115: x0 => x0.isConnected,
      _5117: x0 => x0.parentNode,
      _5119: x0 => x0.childNodes,
      _5120: x0 => x0.firstChild,
      _5127: (x0,x1) => { x0.textContent = x1 },
      _5131: () => globalThis.document,
      _5188: x0 => x0.documentElement,
      _5190: x0 => x0.scrollingElement,
      _5200: x0 => x0.referrer,
      _5204: x0 => x0.readyState,
      _5206: (x0,x1) => { x0.title = x1 },
      _5209: x0 => x0.body,
      _5211: x0 => x0.head,
      _5533: x0 => x0.tagName,
      _5535: (x0,x1) => { x0.id = x1 },
      _5537: (x0,x1) => { x0.className = x1 },
      _5538: x0 => x0.classList,
      _5545: (x0,x1) => { x0.scrollTop = x1 },
      _5552: x0 => x0.clientWidth,
      _5553: x0 => x0.clientHeight,
      _5558: x0 => x0.innerHTML,
      _5559: (x0,x1) => { x0.innerHTML = x1 },
      _5562: x0 => x0.children,
      _5564: x0 => x0.lastElementChild,
      _5864: x0 => x0.clientX,
      _5865: x0 => x0.clientY,
      _5931: x0 => x0.deltaY,
      _5963: x0 => x0.key,
      _5964: x0 => x0.code,
      _6099: x0 => x0.pointerId,
      _7076: x0 => x0.length,
      _9603: (x0,x1) => { x0.cssText = x1 },
      _9611: (x0,x1) => { x0.alignItems = x1 },
      _9657: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9659: (x0,x1) => { x0.background = x1 },
      _9667: (x0,x1) => { x0.backgroundColor = x1 },
      _9669: (x0,x1) => { x0.backgroundImage = x1 },
      _9673: (x0,x1) => { x0.backgroundPosition = x1 },
      _9685: (x0,x1) => { x0.backgroundSize = x1 },
      _9713: (x0,x1) => { x0.border = x1 },
      _9743: (x0,x1) => { x0.borderBottom = x1 },
      _9829: (x0,x1) => { x0.borderRadius = x1 },
      _9865: (x0,x1) => { x0.bottom = x1 },
      _9869: (x0,x1) => { x0.boxShadow = x1 },
      _9881: (x0,x1) => { x0.boxSizing = x1 },
      _9909: (x0,x1) => { x0.color = x1 },
      _9981: (x0,x1) => { x0.cursor = x1 },
      _9991: (x0,x1) => { x0.display = x1 },
      _10023: (x0,x1) => { x0.flex = x1 },
      _10027: (x0,x1) => { x0.flexDirection = x1 },
      _10031: (x0,x1) => { x0.flexGrow = x1 },
      _10035: (x0,x1) => { x0.flexWrap = x1 },
      _10055: (x0,x1) => { x0.fontFamily = x1 },
      _10067: (x0,x1) => { x0.fontSize = x1 },
      _10103: (x0,x1) => { x0.fontWeight = x1 },
      _10113: (x0,x1) => { x0.gap = x1 },
      _10149: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10154: x0 => x0.height,
      _10155: (x0,x1) => { x0.height = x1 },
      _10187: (x0,x1) => { x0.inset = x1 },
      _10205: (x0,x1) => { x0.justifyContent = x1 },
      _10211: (x0,x1) => { x0.left = x1 },
      _10213: (x0,x1) => { x0.letterSpacing = x1 },
      _10223: (x0,x1) => { x0.lineHeight = x1 },
      _10233: (x0,x1) => { x0.listStyle = x1 },
      _10241: (x0,x1) => { x0.margin = x1 },
      _10249: (x0,x1) => { x0.marginBottom = x1 },
      _10259: (x0,x1) => { x0.marginLeft = x1 },
      _10261: (x0,x1) => { x0.marginRight = x1 },
      _10263: (x0,x1) => { x0.marginTop = x1 },
      _10327: (x0,x1) => { x0.maxWidth = x1 },
      _10331: (x0,x1) => { x0.minHeight = x1 },
      _10337: (x0,x1) => { x0.minWidth = x1 },
      _10349: (x0,x1) => { x0.objectFit = x1 },
      _10367: (x0,x1) => { x0.opacity = x1 },
      _10383: (x0,x1) => { x0.overflow = x1 },
      _10431: (x0,x1) => { x0.padding = x1 },
      _10439: (x0,x1) => { x0.paddingBottom = x1 },
      _10451: (x0,x1) => { x0.paddingTop = x1 },
      _10469: (x0,x1) => { x0.perspective = x1 },
      _10471: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10479: (x0,x1) => { x0.pointerEvents = x1 },
      _10481: (x0,x1) => { x0.position = x1 },
      _10511: (x0,x1) => { x0.right = x1 },
      _10691: (x0,x1) => { x0.textAlign = x1 },
      _10707: (x0,x1) => { x0.textDecoration = x1 },
      _10773: (x0,x1) => { x0.top = x1 },
      _10777: (x0,x1) => { x0.transform = x1 },
      _10781: (x0,x1) => { x0.transformOrigin = x1 },
      _10783: (x0,x1) => { x0.transformStyle = x1 },
      _10785: (x0,x1) => { x0.transition = x1 },
      _10801: (x0,x1) => { x0.userSelect = x1 },
      _10845: (x0,x1) => { x0.width = x1 },
      _10873: (x0,x1) => { x0.zIndex = x1 },
      _11213: x0 => x0.name,
      _11550: x0 => x0.top,
      _11553: x0 => x0.left,
      _11560: x0 => x0.width,
      _11562: x0 => x0.height,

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
