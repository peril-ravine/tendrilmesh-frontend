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
      _282: x0 => new BroadcastChannel(x0),
      _283: (x0,x1) => x0.postMessage(x1),
      _284: x0 => x0.close(),
      _285: (x0,x1) => x0.getAttribute(x1),
      _286: (x0,x1) => x0.getElementById(x1),
      _287: (x0,x1,x2) => x0.setProperty(x1,x2),
      _288: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._288(f,arguments.length,x0) }),
      _289: (x0,x1,x2) => x0.prompt(x1,x2),
      _290: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._290(f,arguments.length,x0) }),
      _291: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._291(f,arguments.length,x0) }),
      _292: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._292(f,arguments.length,x0) }),
      _293: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._293(f,arguments.length,x0) }),
      _294: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._294(f,arguments.length,x0) }),
      _295: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._295(f,arguments.length,x0) }),
      _296: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._296(f,arguments.length,x0) }),
      _297: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._297(f,arguments.length,x0) }),
      _298: (x0,x1) => x0.item(x1),
      _299: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._299(f,arguments.length,x0) }),
      _300: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._300(f,arguments.length,x0) }),
      _301: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._301(f,arguments.length,x0) }),
      _302: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._302(f,arguments.length,x0) }),
      _303: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._303(f,arguments.length,x0) }),
      _304: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._304(f,arguments.length,x0) }),
      _305: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._305(f,arguments.length,x0) }),
      _306: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._306(f,arguments.length,x0) }),
      _307: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._307(f,arguments.length,x0) }),
      _308: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._308(f,arguments.length,x0) }),
      _309: (x0,x1) => x0.contains(x1),
      _310: (x0,x1) => x0.remove(x1),
      _311: (x0,x1) => x0.add(x1),
      _312: x0 => x0.click(),
      _313: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._313(f,arguments.length,x0) }),
      _314: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._314(f,arguments.length,x0) }),
      _315: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _316: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._316(f,arguments.length,x0) }),
      _317: (x0,x1) => x0.removeChild(x1),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._320(f,arguments.length,x0) }),
      _321: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._321(f,arguments.length,x0) }),
      _322: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._322(f,arguments.length,x0) }),
      _323: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._323(f,arguments.length,x0) }),
      _324: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._324(f,arguments.length,x0) }),
      _325: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._325(f,arguments.length,x0) }),
      _326: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._326(f,arguments.length,x0) }),
      _327: (x0,x1) => x0.prompt(x1),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: x0 => new MessageEvent(x0),
      _330: (x0,x1) => x0.dispatchEvent(x1),
      _331: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._331(f,arguments.length,x0) }),
      _332: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._332(f,arguments.length,x0) }),
      _333: (x0,x1) => x0.getContext(x1),
      _334: x0 => x0.save(),
      _335: x0 => x0.beginPath(),
      _336: (x0,x1,x2) => x0.moveTo(x1,x2),
      _337: (x0,x1,x2) => x0.lineTo(x1,x2),
      _338: x0 => x0.stroke(),
      _339: x0 => x0.restore(),
      _340: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _341: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._341(f,arguments.length,x0) }),
      _342: (x0,x1) => x0.requestAnimationFrame(x1),
      _343: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _344: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _345: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._345(f,arguments.length,x0) }),
      _346: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._346(f,arguments.length,x0) }),
      _347: (x0,x1,x2) => x0.translate(x1,x2),
      _348: (x0,x1) => x0.rotate(x1),
      _349: x0 => x0.fill(),
      _351: (module,f) => finalizeWrapper(f, function() { return module.exports._351(f,arguments.length) }),
      _352: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _353: (module,f) => finalizeWrapper(f, function() { return module.exports._353(f,arguments.length) }),
      _354: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _355: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._355(f,arguments.length,x0) }),
      _356: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._356(f,arguments.length,x0) }),
      _357: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._357(f,arguments.length,x0) }),
      _358: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._358(f,arguments.length,x0) }),
      _359: (x0,x1) => x0.toggle(x1),
      _360: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._360(f,arguments.length,x0) }),
      _361: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._361(f,arguments.length,x0) }),
      _362: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._362(f,arguments.length,x0) }),
      _363: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._363(f,arguments.length,x0) }),
      _364: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._364(f,arguments.length,x0) }),
      _365: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._365(f,arguments.length,x0) }),
      _366: x0 => x0.getBoundingClientRect(),
      _367: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._367(f,arguments.length,x0) }),
      _368: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._368(f,arguments.length,x0) }),
      _369: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._369(f,arguments.length,x0) }),
      _370: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._370(f,arguments.length,x0) }),
      _371: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._371(f,arguments.length,x0) }),
      _372: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._372(f,arguments.length,x0) }),
      _373: (x0,x1,x2) => x0.setItem(x1,x2),
      _374: (x0,x1) => x0.getItem(x1),
      _375: (x0,x1) => x0.removeItem(x1),
      _376: (x0,x1,x2) => x0.open(x1,x2),
      _377: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._377(f,arguments.length,x0) }),
      _378: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._378(f,arguments.length,x0) }),
      _379: () => new FormData(),
      _380: (x0,x1,x2) => x0.append(x1,x2),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._382(f,arguments.length,x0) }),
      _385: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._385(f,arguments.length,x0) }),
      _386: o => o instanceof Array,
      _392: (a, s) => a.join(s),
      _396: a => a.length,
      _398: (a, i) => a[i],
      _401: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _404: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _405: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _406: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _407: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _408: o => o instanceof Uint8ClampedArray,
      _409: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _410: o => o instanceof Uint16Array,
      _411: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _412: o => o instanceof Int16Array,
      _413: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _414: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _415: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _416: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _417: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _420: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _421: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _422: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _423: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _424: (a, i) => a.push(i),
      _425: (t, s) => t.set(s),
      _427: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _429: o => o.buffer,
      _430: o => o.byteOffset,
      _431: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _432: (b, o) => new DataView(b, o),
      _433: (b, o, l) => new DataView(b, o, l),
      _434: Function.prototype.call.bind(DataView.prototype.getUint8),
      _435: Function.prototype.call.bind(DataView.prototype.setUint8),
      _436: Function.prototype.call.bind(DataView.prototype.getInt8),
      _437: Function.prototype.call.bind(DataView.prototype.setInt8),
      _438: Function.prototype.call.bind(DataView.prototype.getUint16),
      _439: Function.prototype.call.bind(DataView.prototype.setUint16),
      _440: Function.prototype.call.bind(DataView.prototype.getInt16),
      _441: Function.prototype.call.bind(DataView.prototype.setInt16),
      _442: Function.prototype.call.bind(DataView.prototype.getUint32),
      _443: Function.prototype.call.bind(DataView.prototype.setUint32),
      _444: Function.prototype.call.bind(DataView.prototype.getInt32),
      _445: Function.prototype.call.bind(DataView.prototype.setInt32),
      _450: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _451: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _452: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _453: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _454: Function.prototype.call.bind(Number.prototype.toString),
      _455: Function.prototype.call.bind(BigInt.prototype.toString),
      _456: Function.prototype.call.bind(Number.prototype.toString),
      _495: (x0,x1) => { x0.onerror = x1 },
      _497: (x0,x1) => { x0.onload = x1 },
      _514: x0 => x0.status,
      _519: x0 => x0.responseText,
      _563: (x0,x1) => { x0.title = x1 },
      _578: (x0,x1) => { x0.draggable = x1 },
      _584: (x0,x1) => { x0.innerText = x1 },
      _592: x0 => x0.offsetWidth,
      _593: x0 => x0.offsetHeight,
      _594: x0 => x0.style,
      _847: x0 => x0.content,
      _951: (x0,x1) => { x0.target = x1 },
      _978: (x0,x1) => { x0.href = x1 },
      _1024: (x0,x1) => { x0.alt = x1 },
      _1026: (x0,x1) => { x0.src = x1 },
      _1071: (x0,x1) => { x0.src = x1 },
      _1078: (x0,x1) => { x0.allow = x1 },
      _1202: (x0,x1) => { x0.src = x1 },
      _1232: (x0,x1) => { x0.controls = x1 },
      _1452: (x0,x1) => { x0.colSpan = x1 },
      _1511: (x0,x1) => { x0.htmlFor = x1 },
      _1523: (x0,x1) => { x0.accept = x1 },
      _1530: x0 => x0.checked,
      _1531: (x0,x1) => { x0.checked = x1 },
      _1537: x0 => x0.files,
      _1565: (x0,x1) => { x0.name = x1 },
      _1569: (x0,x1) => { x0.placeholder = x1 },
      _1573: (x0,x1) => { x0.required = x1 },
      _1580: x0 => x0.type,
      _1581: (x0,x1) => { x0.type = x1 },
      _1584: x0 => x0.value,
      _1585: (x0,x1) => { x0.value = x1 },
      _1619: (x0,x1) => { x0.disabled = x1 },
      _1634: (x0,x1) => { x0.type = x1 },
      _1674: x0 => x0.value,
      _1675: (x0,x1) => { x0.value = x1 },
      _1693: (x0,x1) => { x0.selected = x1 },
      _1695: (x0,x1) => { x0.value = x1 },
      _1697: (x0,x1) => { x0.text = x1 },
      _1715: (x0,x1) => { x0.maxLength = x1 },
      _1721: (x0,x1) => { x0.placeholder = x1 },
      _1727: (x0,x1) => { x0.rows = x1 },
      _1733: x0 => x0.value,
      _1734: (x0,x1) => { x0.value = x1 },
      _1876: x0 => x0.width,
      _1877: (x0,x1) => { x0.width = x1 },
      _1878: x0 => x0.height,
      _1879: (x0,x1) => { x0.height = x1 },
      _1934: (x0,x1) => { x0.strokeStyle = x1 },
      _1936: (x0,x1) => { x0.fillStyle = x1 },
      _1948: (x0,x1) => { x0.lineWidth = x1 },
      _1950: (x0,x1) => { x0.lineCap = x1 },
      _2267: (x0,x1) => { x0.dropEffect = x1 },
      _2269: (x0,x1) => { x0.effectAllowed = x1 },
      _2284: x0 => x0.dataTransfer,
      _2288: () => globalThis.window,
      _2328: x0 => x0.location,
      _2353: x0 => x0.innerWidth,
      _2611: x0 => x0.localStorage,
      _2620: (x0,x1) => { x0.href = x1 },
      _2626: x0 => x0.hostname,
      _2630: x0 => x0.pathname,
      _2787: x0 => x0.data,
      _2834: (x0,x1) => { x0.onmessage = x1 },
      _3159: x0 => x0.readyState,
      _3168: x0 => x0.protocol,
      _3172: (x0,x1) => { x0.binaryType = x1 },
      _3175: x0 => x0.code,
      _3176: x0 => x0.reason,
      _4844: x0 => x0.target,
      _4893: x0 => x0.length,
      _4896: x0 => x0.length,
      _4940: x0 => x0.parentNode,
      _4943: x0 => x0.firstChild,
      _4950: (x0,x1) => { x0.textContent = x1 },
      _4954: () => globalThis.document,
      _5014: x0 => x0.documentElement,
      _5032: (x0,x1) => { x0.title = x1 },
      _5035: x0 => x0.body,
      _5367: (x0,x1) => { x0.id = x1 },
      _5369: (x0,x1) => { x0.className = x1 },
      _5370: x0 => x0.classList,
      _5377: (x0,x1) => { x0.scrollTop = x1 },
      _5381: x0 => x0.scrollHeight,
      _5391: (x0,x1) => { x0.innerHTML = x1 },
      _5394: x0 => x0.children,
      _6910: x0 => x0.length,
      _9448: (x0,x1) => { x0.alignItems = x1 },
      _9494: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9496: (x0,x1) => { x0.background = x1 },
      _9504: (x0,x1) => { x0.backgroundColor = x1 },
      _9506: (x0,x1) => { x0.backgroundImage = x1 },
      _9510: (x0,x1) => { x0.backgroundPosition = x1 },
      _9522: (x0,x1) => { x0.backgroundSize = x1 },
      _9550: (x0,x1) => { x0.border = x1 },
      _9580: (x0,x1) => { x0.borderBottom = x1 },
      _9654: (x0,x1) => { x0.borderLeft = x1 },
      _9666: (x0,x1) => { x0.borderRadius = x1 },
      _9668: (x0,x1) => { x0.borderRight = x1 },
      _9686: (x0,x1) => { x0.borderTop = x1 },
      _9702: (x0,x1) => { x0.bottom = x1 },
      _9706: (x0,x1) => { x0.boxShadow = x1 },
      _9718: (x0,x1) => { x0.boxSizing = x1 },
      _9746: (x0,x1) => { x0.color = x1 },
      _9818: (x0,x1) => { x0.cursor = x1 },
      _9827: x0 => x0.display,
      _9828: (x0,x1) => { x0.display = x1 },
      _9860: (x0,x1) => { x0.flex = x1 },
      _9864: (x0,x1) => { x0.flexDirection = x1 },
      _9868: (x0,x1) => { x0.flexGrow = x1 },
      _9872: (x0,x1) => { x0.flexWrap = x1 },
      _9892: (x0,x1) => { x0.fontFamily = x1 },
      _9904: (x0,x1) => { x0.fontSize = x1 },
      _9940: (x0,x1) => { x0.fontWeight = x1 },
      _9950: (x0,x1) => { x0.gap = x1 },
      _9986: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _9992: (x0,x1) => { x0.height = x1 },
      _10024: (x0,x1) => { x0.inset = x1 },
      _10042: (x0,x1) => { x0.justifyContent = x1 },
      _10048: (x0,x1) => { x0.left = x1 },
      _10050: (x0,x1) => { x0.letterSpacing = x1 },
      _10060: (x0,x1) => { x0.lineHeight = x1 },
      _10070: (x0,x1) => { x0.listStyle = x1 },
      _10076: (x0,x1) => { x0.listStyleType = x1 },
      _10078: (x0,x1) => { x0.margin = x1 },
      _10086: (x0,x1) => { x0.marginBottom = x1 },
      _10096: (x0,x1) => { x0.marginLeft = x1 },
      _10098: (x0,x1) => { x0.marginRight = x1 },
      _10100: (x0,x1) => { x0.marginTop = x1 },
      _10158: (x0,x1) => { x0.maxHeight = x1 },
      _10164: (x0,x1) => { x0.maxWidth = x1 },
      _10168: (x0,x1) => { x0.minHeight = x1 },
      _10174: (x0,x1) => { x0.minWidth = x1 },
      _10186: (x0,x1) => { x0.objectFit = x1 },
      _10220: (x0,x1) => { x0.overflow = x1 },
      _10254: (x0,x1) => { x0.overflowY = x1 },
      _10268: (x0,x1) => { x0.padding = x1 },
      _10276: (x0,x1) => { x0.paddingBottom = x1 },
      _10288: (x0,x1) => { x0.paddingTop = x1 },
      _10306: (x0,x1) => { x0.perspective = x1 },
      _10308: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10316: (x0,x1) => { x0.pointerEvents = x1 },
      _10318: (x0,x1) => { x0.position = x1 },
      _10348: (x0,x1) => { x0.right = x1 },
      _10528: (x0,x1) => { x0.textAlign = x1 },
      _10544: (x0,x1) => { x0.textDecoration = x1 },
      _10596: (x0,x1) => { x0.textTransform = x1 },
      _10610: (x0,x1) => { x0.top = x1 },
      _10614: (x0,x1) => { x0.transform = x1 },
      _10618: (x0,x1) => { x0.transformOrigin = x1 },
      _10620: (x0,x1) => { x0.transformStyle = x1 },
      _10622: (x0,x1) => { x0.transition = x1 },
      _10638: (x0,x1) => { x0.userSelect = x1 },
      _10674: (x0,x1) => { x0.whiteSpace = x1 },
      _10682: (x0,x1) => { x0.width = x1 },
      _10710: (x0,x1) => { x0.zIndex = x1 },
      _11397: x0 => x0.width,
      _11399: x0 => x0.height,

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
