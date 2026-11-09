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
      _9: () => typeof dartUseDateNowForTicks !== "undefined",
      _10: () => 1000 * performance.now(),
      _11: () => Date.now(),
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
      _272: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._272(f,arguments.length,x0) }),
      _273: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _274: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._274(f,arguments.length,x0) }),
      _275: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._275(f,arguments.length,x0) }),
      _276: (x0,x1) => x0.append(x1),
      _277: (x0,x1) => x0.querySelectorAll(x1),
      _278: (x0,x1) => x0.item(x1),
      _279: (x0,x1) => x0.confirm(x1),
      _280: (x0,x1,x2) => x0.setData(x1,x2),
      _281: (x0,x1) => x0.getData(x1),
      _290: (x0,x1) => x0.querySelector(x1),
      _291: (x0,x1) => x0.alert(x1),
      _300: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._300(f,arguments.length,x0) }),
      _301: (x0,x1) => x0.item(x1),
      _302: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._302(f,arguments.length,x0) }),
      _303: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _304: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._304(f,arguments.length,x0) }),
      _305: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._305(f,arguments.length,x0) }),
      _306: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._306(f,arguments.length,x0) }),
      _307: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._307(f,arguments.length,x0) }),
      _308: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._308(f,arguments.length,x0) }),
      _309: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._309(f,arguments.length,x0) }),
      _310: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._310(f,arguments.length,x0) }),
      _311: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._311(f,arguments.length,x0) }),
      _312: (x0,x1) => x0.namedItem(x1),
      _313: x0 => x0.reset(),
      _314: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._314(f,arguments.length,x0) }),
      _315: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._315(f,arguments.length,x0) }),
      _316: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._316(f,arguments.length,x0) }),
      _317: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._317(f,arguments.length,x0) }),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._320(f,arguments.length,x0) }),
      _321: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._321(f,arguments.length,x0) }),
      _322: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._322(f,arguments.length,x0) }),
      _323: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._323(f,arguments.length,x0) }),
      _324: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._324(f,arguments.length,x0) }),
      _325: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._325(f,arguments.length,x0) }),
      _326: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._326(f,arguments.length,x0) }),
      _327: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._327(f,arguments.length,x0) }),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._329(f,arguments.length,x0) }),
      _330: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._330(f,arguments.length,x0) }),
      _331: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._331(f,arguments.length,x0) }),
      _332: x0 => new MessageEvent(x0),
      _333: (x0,x1) => x0.dispatchEvent(x1),
      _334: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._334(f,arguments.length,x0) }),
      _335: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._335(f,arguments.length,x0) }),
      _336: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._336(f,arguments.length,x0) }),
      _337: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._337(f,arguments.length,x0) }),
      _338: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._338(f,arguments.length,x0) }),
      _339: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._339(f,arguments.length,x0) }),
      _340: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._340(f,arguments.length,x0) }),
      _341: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._341(f,arguments.length,x0) }),
      _342: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._342(f,arguments.length,x0) }),
      _343: (x0,x1,x2) => x0.prompt(x1,x2),
      _344: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._344(f,arguments.length,x0) }),
      _345: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._345(f,arguments.length,x0) }),
      _346: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._346(f,arguments.length,x0) }),
      _347: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._347(f,arguments.length,x0) }),
      _348: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._348(f,arguments.length,x0) }),
      _349: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._349(f,arguments.length,x0) }),
      _350: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._350(f,arguments.length,x0) }),
      _351: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._351(f,arguments.length,x0) }),
      _352: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._352(f,arguments.length,x0) }),
      _353: (x0,x1) => x0.item(x1),
      _354: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._354(f,arguments.length,x0) }),
      _355: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._355(f,arguments.length,x0) }),
      _356: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._356(f,arguments.length,x0) }),
      _357: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._357(f,arguments.length,x0) }),
      _358: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._358(f,arguments.length,x0) }),
      _359: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._359(f,arguments.length,x0) }),
      _360: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._360(f,arguments.length,x0) }),
      _361: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._361(f,arguments.length,x0) }),
      _362: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._362(f,arguments.length,x0) }),
      _363: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._363(f,arguments.length,x0) }),
      _364: (x0,x1) => x0.getElementById(x1),
      _365: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._365(f,arguments.length,x0) }),
      _366: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._366(f,arguments.length,x0) }),
      _367: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._367(f,arguments.length,x0) }),
      _368: x0 => x0.click(),
      _369: (x0,x1) => x0.removeChild(x1),
      _370: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._370(f,arguments.length,x0) }),
      _371: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._371(f,arguments.length,x0) }),
      _372: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._372(f,arguments.length,x0) }),
      _373: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._373(f,arguments.length,x0) }),
      _374: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._374(f,arguments.length,x0) }),
      _375: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._375(f,arguments.length,x0) }),
      _376: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._376(f,arguments.length,x0) }),
      _377: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._377(f,arguments.length,x0) }),
      _378: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._378(f,arguments.length,x0) }),
      _379: (x0,x1) => x0.prompt(x1),
      _380: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._380(f,arguments.length,x0) }),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: x0 => new BroadcastChannel(x0),
      _383: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._383(f,arguments.length,x0) }),
      _384: (x0,x1) => x0.postMessage(x1),
      _385: x0 => x0.close(),
      _386: (x0,x1) => x0.getAttribute(x1),
      _387: (x0,x1) => x0.querySelectorAll(x1),
      _388: (x0,x1,x2) => x0.setProperty(x1,x2),
      _389: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._389(f,arguments.length,x0) }),
      _390: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _391: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._391(f,arguments.length,x0) }),
      _392: (x0,x1) => x0.closest(x1),
      _393: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._393(f,arguments.length,x0) }),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: (x0,x1,x2) => x0.toggle(x1,x2),
      _396: (x0,x1) => x0.getContext(x1),
      _397: x0 => x0.save(),
      _398: x0 => x0.beginPath(),
      _399: (x0,x1,x2) => x0.moveTo(x1,x2),
      _400: (x0,x1,x2) => x0.lineTo(x1,x2),
      _401: x0 => x0.stroke(),
      _402: x0 => x0.restore(),
      _403: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _404: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._404(f,arguments.length,x0) }),
      _405: (x0,x1) => x0.requestAnimationFrame(x1),
      _406: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _407: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _408: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._408(f,arguments.length,x0) }),
      _409: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._409(f,arguments.length,x0) }),
      _410: (x0,x1,x2) => x0.translate(x1,x2),
      _411: (x0,x1) => x0.rotate(x1),
      _412: x0 => x0.fill(),
      _414: (module,f) => finalizeWrapper(f, function() { return module.exports._414(f,arguments.length) }),
      _415: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _416: (module,f) => finalizeWrapper(f, function() { return module.exports._416(f,arguments.length) }),
      _417: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._417(f,arguments.length,x0) }),
      _418: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._418(f,arguments.length,x0) }),
      _419: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._419(f,arguments.length,x0) }),
      _420: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._420(f,arguments.length,x0) }),
      _421: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._421(f,arguments.length,x0) }),
      _422: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._422(f,arguments.length,x0) }),
      _423: (x0,x1) => x0.toggle(x1),
      _424: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._424(f,arguments.length,x0) }),
      _425: (x0,x1) => x0.contains(x1),
      _426: (x0,x1) => x0.add(x1),
      _427: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._427(f,arguments.length,x0) }),
      _428: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._428(f,arguments.length,x0) }),
      _429: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._429(f,arguments.length,x0) }),
      _430: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._430(f,arguments.length,x0) }),
      _431: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._431(f,arguments.length,x0) }),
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
      _448: (x0,x1) => x0.remove(x1),
      _449: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._449(f,arguments.length,x0) }),
      _450: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._450(f,arguments.length,x0) }),
      _451: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._451(f,arguments.length,x0) }),
      _452: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._452(f,arguments.length,x0) }),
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
      _464: x0 => x0.focus(),
      _465: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _466: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._466(f,arguments.length,x0) }),
      _467: (x0,x1) => x0.hasAttribute(x1),
      _468: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._468(f,arguments.length,x0) }),
      _469: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._469(f,arguments.length,x0) }),
      _470: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _471: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._471(f,arguments.length,x0) }),
      _472: (x0,x1) => x0.createTextNode(x1),
      _473: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _474: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._474(f,arguments.length,x0) }),
      _475: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._475(f,arguments.length,x0) }),
      _476: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._476(f,arguments.length,x0) }),
      _477: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._477(f,arguments.length,x0) }),
      _478: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._478(f,arguments.length,x0) }),
      _479: (x0,x1,x2) => x0.scale(x1,x2),
      _480: (x0,x1) => x0.getComputedStyle(x1),
      _481: (x0,x1) => x0.getPropertyValue(x1),
      _482: x0 => x0.play(),
      _483: x0 => x0.pause(),
      _484: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._484(f,arguments.length,x0) }),
      _485: x0 => x0.getBoundingClientRect(),
      _486: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._486(f,arguments.length,x0) }),
      _487: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._487(f,arguments.length,x0) }),
      _488: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._488(f,arguments.length,x0) }),
      _489: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._489(f,arguments.length,x0) }),
      _490: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._490(f,arguments.length,x0) }),
      _491: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._491(f,arguments.length,x0) }),
      _492: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._492(f,arguments.length,x0) }),
      _493: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._493(f,arguments.length,x0) }),
      _494: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _495: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._495(f,arguments.length,x0) }),
      _496: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._496(f,arguments.length,x0) }),
      _497: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._497(f,arguments.length,x0) }),
      _498: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._498(f,arguments.length,x0) }),
      _499: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._499(f,arguments.length,x0) }),
      _500: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._500(f,arguments.length,x0) }),
      _501: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._501(f,arguments.length,x0) }),
      _502: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._502(f,arguments.length,x0) }),
      _503: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._503(f,arguments.length,x0) }),
      _504: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._504(f,arguments.length,x0) }),
      _505: (x0,x1) => x0.removeProperty(x1),
      _506: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._506(f,arguments.length,x0) }),
      _507: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._507(f,arguments.length,x0) }),
      _508: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._508(f,arguments.length,x0) }),
      _509: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._509(f,arguments.length,x0) }),
      _510: x0 => x0.scrollIntoView(),
      _511: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._511(f,arguments.length,x0) }),
      _512: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._512(f,arguments.length,x0) }),
      _513: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._513(f,arguments.length,x0) }),
      _514: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._514(f,arguments.length,x0) }),
      _515: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._515(f,arguments.length,x0) }),
      _516: x0 => ({once: x0}),
      _517: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._517(f,arguments.length,x0) }),
      _518: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._518(f,arguments.length,x0) }),
      _519: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._519(f,arguments.length,x0) }),
      _520: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._520(f,arguments.length,x0) }),
      _521: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._521(f,arguments.length,x0) }),
      _522: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._522(f,arguments.length,x0) }),
      _523: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._523(f,arguments.length,x0) }),
      _524: x0 => x0.disconnect(),
      _525: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._525(f,arguments.length,x0,x1) }),
      _526: x0 => new MutationObserver(x0),
      _527: () => ({}),
      _528: (x0,x1,x2) => x0.observe(x1,x2),
      _529: (x0,x1,x2) => x0.setItem(x1,x2),
      _530: (x0,x1) => x0.getItem(x1),
      _531: (x0,x1) => x0.removeItem(x1),
      _532: x0 => new CustomEvent(x0),
      _533: (x0,x1,x2) => x0.open(x1,x2),
      _534: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._534(f,arguments.length,x0) }),
      _535: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._535(f,arguments.length,x0) }),
      _536: () => new FormData(),
      _537: (x0,x1,x2) => x0.append(x1,x2),
      _538: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._538(f,arguments.length,x0) }),
      _539: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._539(f,arguments.length,x0) }),
      _542: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._542(f,arguments.length,x0) }),
      _543: o => o instanceof Array,
      _549: (a, s) => a.join(s),
      _553: a => a.length,
      _555: (a, i) => a[i],
      _558: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _561: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _562: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _563: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _564: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _565: o => o instanceof Uint8ClampedArray,
      _566: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _567: o => o instanceof Uint16Array,
      _568: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _569: o => o instanceof Int16Array,
      _570: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _571: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _572: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _573: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _574: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _577: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _578: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _579: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _580: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _581: (a, i) => a.push(i),
      _582: (t, s) => t.set(s),
      _584: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _586: o => o.buffer,
      _587: o => o.byteOffset,
      _588: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _589: (b, o) => new DataView(b, o),
      _590: (b, o, l) => new DataView(b, o, l),
      _591: Function.prototype.call.bind(DataView.prototype.getUint8),
      _592: Function.prototype.call.bind(DataView.prototype.setUint8),
      _593: Function.prototype.call.bind(DataView.prototype.getInt8),
      _594: Function.prototype.call.bind(DataView.prototype.setInt8),
      _595: Function.prototype.call.bind(DataView.prototype.getUint16),
      _596: Function.prototype.call.bind(DataView.prototype.setUint16),
      _597: Function.prototype.call.bind(DataView.prototype.getInt16),
      _598: Function.prototype.call.bind(DataView.prototype.setInt16),
      _599: Function.prototype.call.bind(DataView.prototype.getUint32),
      _600: Function.prototype.call.bind(DataView.prototype.setUint32),
      _601: Function.prototype.call.bind(DataView.prototype.getInt32),
      _602: Function.prototype.call.bind(DataView.prototype.setInt32),
      _607: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _608: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _609: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _610: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _611: Function.prototype.call.bind(Number.prototype.toString),
      _612: Function.prototype.call.bind(BigInt.prototype.toString),
      _613: Function.prototype.call.bind(Number.prototype.toString),
      _614: (d, digits) => d.toFixed(digits),
      _617: (d, precision) => d.toPrecision(precision),
      _652: (x0,x1) => { x0.onerror = x1 },
      _654: (x0,x1) => { x0.onload = x1 },
      _671: x0 => x0.status,
      _676: x0 => x0.responseText,
      _719: (x0,x1) => { x0.title = x1 },
      _734: (x0,x1) => { x0.draggable = x1 },
      _740: (x0,x1) => { x0.innerText = x1 },
      _748: x0 => x0.offsetWidth,
      _749: x0 => x0.offsetHeight,
      _750: x0 => x0.style,
      _947: x0 => x0.dataset,
      _954: (x0,x1) => x0[x1],
      _955: (x0,x1,x2) => { x0[x1] = x2 },
      _1003: x0 => x0.content,
      _1107: (x0,x1) => { x0.target = x1 },
      _1134: (x0,x1) => { x0.href = x1 },
      _1180: (x0,x1) => { x0.alt = x1 },
      _1182: (x0,x1) => { x0.src = x1 },
      _1206: (x0,x1) => { x0.loading = x1 },
      _1227: (x0,x1) => { x0.src = x1 },
      _1234: (x0,x1) => { x0.allow = x1 },
      _1356: (x0,x1) => { x0.src = x1 },
      _1364: (x0,x1) => { x0.preload = x1 },
      _1368: x0 => x0.currentTime,
      _1369: (x0,x1) => { x0.currentTime = x1 },
      _1370: x0 => x0.duration,
      _1371: x0 => x0.paused,
      _1386: (x0,x1) => { x0.controls = x1 },
      _1606: (x0,x1) => { x0.colSpan = x1 },
      _1660: x0 => x0.elements,
      _1664: (x0,x1) => { x0.htmlFor = x1 },
      _1676: (x0,x1) => { x0.accept = x1 },
      _1683: x0 => x0.checked,
      _1684: (x0,x1) => { x0.checked = x1 },
      _1690: x0 => x0.files,
      _1712: (x0,x1) => { x0.min = x1 },
      _1717: x0 => x0.name,
      _1718: (x0,x1) => { x0.name = x1 },
      _1722: (x0,x1) => { x0.placeholder = x1 },
      _1726: (x0,x1) => { x0.required = x1 },
      _1732: (x0,x1) => { x0.step = x1 },
      _1733: x0 => x0.type,
      _1734: (x0,x1) => { x0.type = x1 },
      _1737: x0 => x0.value,
      _1738: (x0,x1) => { x0.value = x1 },
      _1749: x0 => x0.selectionStart,
      _1772: (x0,x1) => { x0.disabled = x1 },
      _1787: (x0,x1) => { x0.type = x1 },
      _1827: x0 => x0.value,
      _1828: (x0,x1) => { x0.value = x1 },
      _1846: (x0,x1) => { x0.selected = x1 },
      _1848: (x0,x1) => { x0.value = x1 },
      _1850: (x0,x1) => { x0.text = x1 },
      _1868: (x0,x1) => { x0.maxLength = x1 },
      _1871: x0 => x0.name,
      _1872: (x0,x1) => { x0.name = x1 },
      _1874: (x0,x1) => { x0.placeholder = x1 },
      _1878: (x0,x1) => { x0.required = x1 },
      _1880: (x0,x1) => { x0.rows = x1 },
      _1886: x0 => x0.value,
      _1887: (x0,x1) => { x0.value = x1 },
      _2009: x0 => x0.content,
      _2029: x0 => x0.width,
      _2030: (x0,x1) => { x0.width = x1 },
      _2031: x0 => x0.height,
      _2032: (x0,x1) => { x0.height = x1 },
      _2086: (x0,x1) => { x0.strokeStyle = x1 },
      _2088: (x0,x1) => { x0.fillStyle = x1 },
      _2100: (x0,x1) => { x0.lineWidth = x1 },
      _2102: (x0,x1) => { x0.lineCap = x1 },
      _2419: (x0,x1) => { x0.dropEffect = x1 },
      _2421: (x0,x1) => { x0.effectAllowed = x1 },
      _2436: x0 => x0.dataTransfer,
      _2440: () => globalThis.window,
      _2479: x0 => x0.location,
      _2480: x0 => x0.history,
      _2504: x0 => x0.innerWidth,
      _2514: x0 => x0.devicePixelRatio,
      _2762: x0 => x0.localStorage,
      _2771: (x0,x1) => { x0.href = x1 },
      _2777: x0 => x0.hostname,
      _2781: x0 => x0.pathname,
      _2785: x0 => x0.hash,
      _2937: x0 => x0.data,
      _2984: (x0,x1) => { x0.onmessage = x1 },
      _3309: x0 => x0.readyState,
      _3318: x0 => x0.protocol,
      _3322: (x0,x1) => { x0.binaryType = x1 },
      _3325: x0 => x0.code,
      _3326: x0 => x0.reason,
      _4994: x0 => x0.target,
      _5043: x0 => x0.length,
      _5045: x0 => x0.length,
      _5049: (x0,x1) => { x0.childList = x1 },
      _5055: (x0,x1) => { x0.subtree = x1 },
      _5081: x0 => x0.nodeType,
      _5084: x0 => x0.isConnected,
      _5086: x0 => x0.parentNode,
      _5088: x0 => x0.childNodes,
      _5089: x0 => x0.firstChild,
      _5096: (x0,x1) => { x0.textContent = x1 },
      _5100: () => globalThis.document,
      _5157: x0 => x0.documentElement,
      _5173: x0 => x0.readyState,
      _5175: (x0,x1) => { x0.title = x1 },
      _5178: x0 => x0.body,
      _5191: x0 => x0.hidden,
      _5505: x0 => x0.tagName,
      _5507: (x0,x1) => { x0.id = x1 },
      _5509: (x0,x1) => { x0.className = x1 },
      _5510: x0 => x0.classList,
      _5517: (x0,x1) => { x0.scrollTop = x1 },
      _5521: x0 => x0.scrollHeight,
      _5524: x0 => x0.clientWidth,
      _5525: x0 => x0.clientHeight,
      _5530: x0 => x0.innerHTML,
      _5531: (x0,x1) => { x0.innerHTML = x1 },
      _5534: x0 => x0.children,
      _5536: x0 => x0.lastElementChild,
      _5837: x0 => x0.clientX,
      _5936: x0 => x0.key,
      _7049: x0 => x0.length,
      _9577: (x0,x1) => { x0.cssText = x1 },
      _9585: (x0,x1) => { x0.alignItems = x1 },
      _9631: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9633: (x0,x1) => { x0.background = x1 },
      _9641: (x0,x1) => { x0.backgroundColor = x1 },
      _9643: (x0,x1) => { x0.backgroundImage = x1 },
      _9647: (x0,x1) => { x0.backgroundPosition = x1 },
      _9659: (x0,x1) => { x0.backgroundSize = x1 },
      _9687: (x0,x1) => { x0.border = x1 },
      _9717: (x0,x1) => { x0.borderBottom = x1 },
      _9791: (x0,x1) => { x0.borderLeft = x1 },
      _9803: (x0,x1) => { x0.borderRadius = x1 },
      _9805: (x0,x1) => { x0.borderRight = x1 },
      _9823: (x0,x1) => { x0.borderTop = x1 },
      _9839: (x0,x1) => { x0.bottom = x1 },
      _9843: (x0,x1) => { x0.boxShadow = x1 },
      _9855: (x0,x1) => { x0.boxSizing = x1 },
      _9883: (x0,x1) => { x0.color = x1 },
      _9955: (x0,x1) => { x0.cursor = x1 },
      _9964: x0 => x0.display,
      _9965: (x0,x1) => { x0.display = x1 },
      _9997: (x0,x1) => { x0.flex = x1 },
      _10001: (x0,x1) => { x0.flexDirection = x1 },
      _10005: (x0,x1) => { x0.flexGrow = x1 },
      _10009: (x0,x1) => { x0.flexWrap = x1 },
      _10029: (x0,x1) => { x0.fontFamily = x1 },
      _10041: (x0,x1) => { x0.fontSize = x1 },
      _10077: (x0,x1) => { x0.fontWeight = x1 },
      _10087: (x0,x1) => { x0.gap = x1 },
      _10123: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10128: x0 => x0.height,
      _10129: (x0,x1) => { x0.height = x1 },
      _10161: (x0,x1) => { x0.inset = x1 },
      _10179: (x0,x1) => { x0.justifyContent = x1 },
      _10185: (x0,x1) => { x0.left = x1 },
      _10187: (x0,x1) => { x0.letterSpacing = x1 },
      _10197: (x0,x1) => { x0.lineHeight = x1 },
      _10207: (x0,x1) => { x0.listStyle = x1 },
      _10213: (x0,x1) => { x0.listStyleType = x1 },
      _10215: (x0,x1) => { x0.margin = x1 },
      _10223: (x0,x1) => { x0.marginBottom = x1 },
      _10233: (x0,x1) => { x0.marginLeft = x1 },
      _10235: (x0,x1) => { x0.marginRight = x1 },
      _10237: (x0,x1) => { x0.marginTop = x1 },
      _10295: (x0,x1) => { x0.maxHeight = x1 },
      _10301: (x0,x1) => { x0.maxWidth = x1 },
      _10305: (x0,x1) => { x0.minHeight = x1 },
      _10311: (x0,x1) => { x0.minWidth = x1 },
      _10323: (x0,x1) => { x0.objectFit = x1 },
      _10341: (x0,x1) => { x0.opacity = x1 },
      _10357: (x0,x1) => { x0.overflow = x1 },
      _10391: (x0,x1) => { x0.overflowY = x1 },
      _10405: (x0,x1) => { x0.padding = x1 },
      _10413: (x0,x1) => { x0.paddingBottom = x1 },
      _10425: (x0,x1) => { x0.paddingTop = x1 },
      _10443: (x0,x1) => { x0.perspective = x1 },
      _10445: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10453: (x0,x1) => { x0.pointerEvents = x1 },
      _10455: (x0,x1) => { x0.position = x1 },
      _10485: (x0,x1) => { x0.right = x1 },
      _10665: (x0,x1) => { x0.textAlign = x1 },
      _10681: (x0,x1) => { x0.textDecoration = x1 },
      _10733: (x0,x1) => { x0.textTransform = x1 },
      _10747: (x0,x1) => { x0.top = x1 },
      _10751: (x0,x1) => { x0.transform = x1 },
      _10755: (x0,x1) => { x0.transformOrigin = x1 },
      _10757: (x0,x1) => { x0.transformStyle = x1 },
      _10759: (x0,x1) => { x0.transition = x1 },
      _10775: (x0,x1) => { x0.userSelect = x1 },
      _10811: (x0,x1) => { x0.whiteSpace = x1 },
      _10819: (x0,x1) => { x0.width = x1 },
      _10847: (x0,x1) => { x0.zIndex = x1 },
      _11527: x0 => x0.left,
      _11534: x0 => x0.width,
      _11536: x0 => x0.height,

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
