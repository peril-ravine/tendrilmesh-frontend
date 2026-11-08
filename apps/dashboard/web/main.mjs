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
      _282: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._282(f,arguments.length,x0) }),
      _283: (x0,x1) => x0.item(x1),
      _284: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._284(f,arguments.length,x0) }),
      _285: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _286: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._286(f,arguments.length,x0) }),
      _287: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._287(f,arguments.length,x0) }),
      _288: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._288(f,arguments.length,x0) }),
      _289: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._289(f,arguments.length,x0) }),
      _290: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._290(f,arguments.length,x0) }),
      _291: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._291(f,arguments.length,x0) }),
      _292: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._292(f,arguments.length,x0) }),
      _293: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._293(f,arguments.length,x0) }),
      _294: (x0,x1) => x0.namedItem(x1),
      _295: x0 => x0.reset(),
      _296: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._296(f,arguments.length,x0) }),
      _297: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._297(f,arguments.length,x0) }),
      _298: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._298(f,arguments.length,x0) }),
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
      _309: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._309(f,arguments.length,x0) }),
      _310: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._310(f,arguments.length,x0) }),
      _311: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._311(f,arguments.length,x0) }),
      _312: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._312(f,arguments.length,x0) }),
      _313: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._313(f,arguments.length,x0) }),
      _314: x0 => new MessageEvent(x0),
      _315: (x0,x1) => x0.dispatchEvent(x1),
      _316: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._316(f,arguments.length,x0) }),
      _317: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._317(f,arguments.length,x0) }),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._320(f,arguments.length,x0) }),
      _321: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._321(f,arguments.length,x0) }),
      _322: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._322(f,arguments.length,x0) }),
      _323: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._323(f,arguments.length,x0) }),
      _324: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._324(f,arguments.length,x0) }),
      _325: (x0,x1,x2) => x0.prompt(x1,x2),
      _326: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._326(f,arguments.length,x0) }),
      _327: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._327(f,arguments.length,x0) }),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._329(f,arguments.length,x0) }),
      _330: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._330(f,arguments.length,x0) }),
      _331: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._331(f,arguments.length,x0) }),
      _332: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._332(f,arguments.length,x0) }),
      _333: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._333(f,arguments.length,x0) }),
      _334: (x0,x1) => x0.item(x1),
      _335: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._335(f,arguments.length,x0) }),
      _336: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._336(f,arguments.length,x0) }),
      _337: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._337(f,arguments.length,x0) }),
      _338: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._338(f,arguments.length,x0) }),
      _339: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._339(f,arguments.length,x0) }),
      _340: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._340(f,arguments.length,x0) }),
      _341: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._341(f,arguments.length,x0) }),
      _342: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._342(f,arguments.length,x0) }),
      _343: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._343(f,arguments.length,x0) }),
      _344: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._344(f,arguments.length,x0) }),
      _345: (x0,x1) => x0.contains(x1),
      _346: (x0,x1) => x0.remove(x1),
      _347: (x0,x1) => x0.add(x1),
      _348: x0 => x0.click(),
      _349: (x0,x1) => x0.getElementById(x1),
      _350: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._350(f,arguments.length,x0) }),
      _351: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._351(f,arguments.length,x0) }),
      _352: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._352(f,arguments.length,x0) }),
      _353: (x0,x1) => x0.removeChild(x1),
      _354: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._354(f,arguments.length,x0) }),
      _355: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._355(f,arguments.length,x0) }),
      _356: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._356(f,arguments.length,x0) }),
      _357: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._357(f,arguments.length,x0) }),
      _358: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._358(f,arguments.length,x0) }),
      _359: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._359(f,arguments.length,x0) }),
      _360: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._360(f,arguments.length,x0) }),
      _361: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._361(f,arguments.length,x0) }),
      _362: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._362(f,arguments.length,x0) }),
      _363: (x0,x1) => x0.prompt(x1),
      _364: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._364(f,arguments.length,x0) }),
      _365: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._365(f,arguments.length,x0) }),
      _366: x0 => new BroadcastChannel(x0),
      _367: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._367(f,arguments.length,x0) }),
      _368: (x0,x1) => x0.postMessage(x1),
      _369: x0 => x0.close(),
      _370: (x0,x1) => x0.getAttribute(x1),
      _371: (x0,x1) => x0.querySelectorAll(x1),
      _372: (x0,x1,x2) => x0.setProperty(x1,x2),
      _373: (x0,x1) => x0.closest(x1),
      _374: (x0,x1) => x0.hasAttribute(x1),
      _375: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._375(f,arguments.length,x0) }),
      _376: (x0,x1) => x0.querySelector(x1),
      _377: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._377(f,arguments.length,x0) }),
      _378: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _379: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._379(f,arguments.length,x0) }),
      _380: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._380(f,arguments.length,x0) }),
      _381: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _382: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._382(f,arguments.length,x0) }),
      _383: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._383(f,arguments.length,x0) }),
      _384: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._384(f,arguments.length,x0) }),
      _385: (x0,x1,x2) => x0.toggle(x1,x2),
      _386: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._386(f,arguments.length,x0) }),
      _387: (x0,x1) => x0.alert(x1),
      _388: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._388(f,arguments.length,x0) }),
      _389: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._389(f,arguments.length,x0) }),
      _390: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._390(f,arguments.length,x0) }),
      _391: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._391(f,arguments.length,x0) }),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._393(f,arguments.length,x0) }),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: x0 => x0.focus(),
      _396: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _397: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._397(f,arguments.length,x0) }),
      _398: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._398(f,arguments.length,x0) }),
      _399: (x0,x1) => x0.getContext(x1),
      _400: x0 => x0.save(),
      _401: x0 => x0.beginPath(),
      _402: (x0,x1,x2) => x0.moveTo(x1,x2),
      _403: (x0,x1,x2) => x0.lineTo(x1,x2),
      _404: x0 => x0.stroke(),
      _405: x0 => x0.restore(),
      _406: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _407: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._407(f,arguments.length,x0) }),
      _408: (x0,x1) => x0.requestAnimationFrame(x1),
      _409: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _410: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _411: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._411(f,arguments.length,x0) }),
      _412: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._412(f,arguments.length,x0) }),
      _413: (x0,x1,x2) => x0.translate(x1,x2),
      _414: (x0,x1) => x0.rotate(x1),
      _415: x0 => x0.fill(),
      _417: (module,f) => finalizeWrapper(f, function() { return module.exports._417(f,arguments.length) }),
      _418: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _419: (module,f) => finalizeWrapper(f, function() { return module.exports._419(f,arguments.length) }),
      _420: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._420(f,arguments.length,x0) }),
      _421: (x0,x1) => x0.toggle(x1),
      _422: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._422(f,arguments.length,x0) }),
      _423: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._423(f,arguments.length,x0) }),
      _424: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._424(f,arguments.length,x0) }),
      _425: (x0,x1) => x0.createTextNode(x1),
      _426: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _427: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._427(f,arguments.length,x0) }),
      _428: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._428(f,arguments.length,x0) }),
      _429: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._429(f,arguments.length,x0) }),
      _430: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._430(f,arguments.length,x0) }),
      _431: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._431(f,arguments.length,x0) }),
      _432: (x0,x1,x2) => x0.scale(x1,x2),
      _433: (x0,x1) => x0.getComputedStyle(x1),
      _434: (x0,x1) => x0.getPropertyValue(x1),
      _435: x0 => x0.play(),
      _436: x0 => x0.pause(),
      _437: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._437(f,arguments.length,x0) }),
      _438: x0 => x0.getBoundingClientRect(),
      _439: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._439(f,arguments.length,x0) }),
      _440: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._440(f,arguments.length,x0) }),
      _441: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._441(f,arguments.length,x0) }),
      _442: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._442(f,arguments.length,x0) }),
      _443: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._443(f,arguments.length,x0) }),
      _444: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._444(f,arguments.length,x0) }),
      _445: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._445(f,arguments.length,x0) }),
      _446: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._446(f,arguments.length,x0) }),
      _447: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _448: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._448(f,arguments.length,x0) }),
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
      _462: x0 => x0.scrollIntoView(),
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
      _481: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._481(f,arguments.length,x0) }),
      _482: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._482(f,arguments.length,x0) }),
      _483: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._483(f,arguments.length,x0) }),
      _484: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._484(f,arguments.length,x0) }),
      _485: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._485(f,arguments.length,x0) }),
      _486: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._486(f,arguments.length,x0) }),
      _487: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._487(f,arguments.length,x0) }),
      _488: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._488(f,arguments.length,x0) }),
      _489: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._489(f,arguments.length,x0) }),
      _490: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._490(f,arguments.length,x0) }),
      _491: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._491(f,arguments.length,x0) }),
      _492: (x0,x1,x2) => x0.setItem(x1,x2),
      _493: (x0,x1) => x0.getItem(x1),
      _494: (x0,x1) => x0.removeItem(x1),
      _495: x0 => new CustomEvent(x0),
      _496: (x0,x1,x2) => x0.open(x1,x2),
      _497: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._497(f,arguments.length,x0) }),
      _498: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._498(f,arguments.length,x0) }),
      _499: () => new FormData(),
      _500: (x0,x1,x2) => x0.append(x1,x2),
      _501: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._501(f,arguments.length,x0) }),
      _502: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._502(f,arguments.length,x0) }),
      _505: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._505(f,arguments.length,x0) }),
      _506: o => o instanceof Array,
      _512: (a, s) => a.join(s),
      _516: a => a.length,
      _518: (a, i) => a[i],
      _521: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _524: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _525: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _526: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _527: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _528: o => o instanceof Uint8ClampedArray,
      _529: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _530: o => o instanceof Uint16Array,
      _531: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _532: o => o instanceof Int16Array,
      _533: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _534: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _535: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _536: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _537: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _540: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _541: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _542: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _543: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _544: (a, i) => a.push(i),
      _545: (t, s) => t.set(s),
      _547: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _549: o => o.buffer,
      _550: o => o.byteOffset,
      _551: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _552: (b, o) => new DataView(b, o),
      _553: (b, o, l) => new DataView(b, o, l),
      _554: Function.prototype.call.bind(DataView.prototype.getUint8),
      _555: Function.prototype.call.bind(DataView.prototype.setUint8),
      _556: Function.prototype.call.bind(DataView.prototype.getInt8),
      _557: Function.prototype.call.bind(DataView.prototype.setInt8),
      _558: Function.prototype.call.bind(DataView.prototype.getUint16),
      _559: Function.prototype.call.bind(DataView.prototype.setUint16),
      _560: Function.prototype.call.bind(DataView.prototype.getInt16),
      _561: Function.prototype.call.bind(DataView.prototype.setInt16),
      _562: Function.prototype.call.bind(DataView.prototype.getUint32),
      _563: Function.prototype.call.bind(DataView.prototype.setUint32),
      _564: Function.prototype.call.bind(DataView.prototype.getInt32),
      _565: Function.prototype.call.bind(DataView.prototype.setInt32),
      _570: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _571: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _572: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _573: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _574: Function.prototype.call.bind(Number.prototype.toString),
      _575: Function.prototype.call.bind(BigInt.prototype.toString),
      _576: Function.prototype.call.bind(Number.prototype.toString),
      _577: (d, digits) => d.toFixed(digits),
      _615: (x0,x1) => { x0.onerror = x1 },
      _617: (x0,x1) => { x0.onload = x1 },
      _634: x0 => x0.status,
      _639: x0 => x0.responseText,
      _682: (x0,x1) => { x0.title = x1 },
      _697: (x0,x1) => { x0.draggable = x1 },
      _703: (x0,x1) => { x0.innerText = x1 },
      _711: x0 => x0.offsetWidth,
      _712: x0 => x0.offsetHeight,
      _713: x0 => x0.style,
      _910: x0 => x0.dataset,
      _917: (x0,x1) => x0[x1],
      _918: (x0,x1,x2) => { x0[x1] = x2 },
      _966: x0 => x0.content,
      _1070: (x0,x1) => { x0.target = x1 },
      _1097: (x0,x1) => { x0.href = x1 },
      _1143: (x0,x1) => { x0.alt = x1 },
      _1145: (x0,x1) => { x0.src = x1 },
      _1169: (x0,x1) => { x0.loading = x1 },
      _1190: (x0,x1) => { x0.src = x1 },
      _1197: (x0,x1) => { x0.allow = x1 },
      _1319: (x0,x1) => { x0.src = x1 },
      _1327: (x0,x1) => { x0.preload = x1 },
      _1331: x0 => x0.currentTime,
      _1332: (x0,x1) => { x0.currentTime = x1 },
      _1333: x0 => x0.duration,
      _1334: x0 => x0.paused,
      _1349: (x0,x1) => { x0.controls = x1 },
      _1569: (x0,x1) => { x0.colSpan = x1 },
      _1623: x0 => x0.elements,
      _1627: (x0,x1) => { x0.htmlFor = x1 },
      _1639: (x0,x1) => { x0.accept = x1 },
      _1646: x0 => x0.checked,
      _1647: (x0,x1) => { x0.checked = x1 },
      _1653: x0 => x0.files,
      _1675: (x0,x1) => { x0.min = x1 },
      _1680: x0 => x0.name,
      _1681: (x0,x1) => { x0.name = x1 },
      _1685: (x0,x1) => { x0.placeholder = x1 },
      _1689: (x0,x1) => { x0.required = x1 },
      _1695: (x0,x1) => { x0.step = x1 },
      _1696: x0 => x0.type,
      _1697: (x0,x1) => { x0.type = x1 },
      _1700: x0 => x0.value,
      _1701: (x0,x1) => { x0.value = x1 },
      _1712: x0 => x0.selectionStart,
      _1735: (x0,x1) => { x0.disabled = x1 },
      _1750: (x0,x1) => { x0.type = x1 },
      _1790: x0 => x0.value,
      _1791: (x0,x1) => { x0.value = x1 },
      _1809: (x0,x1) => { x0.selected = x1 },
      _1811: (x0,x1) => { x0.value = x1 },
      _1813: (x0,x1) => { x0.text = x1 },
      _1831: (x0,x1) => { x0.maxLength = x1 },
      _1834: x0 => x0.name,
      _1835: (x0,x1) => { x0.name = x1 },
      _1837: (x0,x1) => { x0.placeholder = x1 },
      _1841: (x0,x1) => { x0.required = x1 },
      _1843: (x0,x1) => { x0.rows = x1 },
      _1849: x0 => x0.value,
      _1850: (x0,x1) => { x0.value = x1 },
      _1972: x0 => x0.content,
      _1992: x0 => x0.width,
      _1993: (x0,x1) => { x0.width = x1 },
      _1994: x0 => x0.height,
      _1995: (x0,x1) => { x0.height = x1 },
      _2049: (x0,x1) => { x0.strokeStyle = x1 },
      _2051: (x0,x1) => { x0.fillStyle = x1 },
      _2063: (x0,x1) => { x0.lineWidth = x1 },
      _2065: (x0,x1) => { x0.lineCap = x1 },
      _2382: (x0,x1) => { x0.dropEffect = x1 },
      _2384: (x0,x1) => { x0.effectAllowed = x1 },
      _2399: x0 => x0.dataTransfer,
      _2403: () => globalThis.window,
      _2442: x0 => x0.location,
      _2443: x0 => x0.history,
      _2467: x0 => x0.innerWidth,
      _2477: x0 => x0.devicePixelRatio,
      _2725: x0 => x0.localStorage,
      _2734: (x0,x1) => { x0.href = x1 },
      _2740: x0 => x0.hostname,
      _2744: x0 => x0.pathname,
      _2748: x0 => x0.hash,
      _2900: x0 => x0.data,
      _2947: (x0,x1) => { x0.onmessage = x1 },
      _3272: x0 => x0.readyState,
      _3281: x0 => x0.protocol,
      _3285: (x0,x1) => { x0.binaryType = x1 },
      _3288: x0 => x0.code,
      _3289: x0 => x0.reason,
      _4957: x0 => x0.target,
      _5006: x0 => x0.length,
      _5008: x0 => x0.length,
      _5052: x0 => x0.parentNode,
      _5055: x0 => x0.firstChild,
      _5062: (x0,x1) => { x0.textContent = x1 },
      _5066: () => globalThis.document,
      _5123: x0 => x0.documentElement,
      _5141: (x0,x1) => { x0.title = x1 },
      _5144: x0 => x0.body,
      _5473: (x0,x1) => { x0.id = x1 },
      _5475: (x0,x1) => { x0.className = x1 },
      _5476: x0 => x0.classList,
      _5483: (x0,x1) => { x0.scrollTop = x1 },
      _5487: x0 => x0.scrollHeight,
      _5490: x0 => x0.clientWidth,
      _5491: x0 => x0.clientHeight,
      _5496: x0 => x0.innerHTML,
      _5497: (x0,x1) => { x0.innerHTML = x1 },
      _5500: x0 => x0.children,
      _5502: x0 => x0.lastElementChild,
      _5803: x0 => x0.clientX,
      _5902: x0 => x0.key,
      _7015: x0 => x0.length,
      _9544: (x0,x1) => { x0.cssText = x1 },
      _9552: (x0,x1) => { x0.alignItems = x1 },
      _9598: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9600: (x0,x1) => { x0.background = x1 },
      _9608: (x0,x1) => { x0.backgroundColor = x1 },
      _9610: (x0,x1) => { x0.backgroundImage = x1 },
      _9614: (x0,x1) => { x0.backgroundPosition = x1 },
      _9626: (x0,x1) => { x0.backgroundSize = x1 },
      _9654: (x0,x1) => { x0.border = x1 },
      _9684: (x0,x1) => { x0.borderBottom = x1 },
      _9758: (x0,x1) => { x0.borderLeft = x1 },
      _9770: (x0,x1) => { x0.borderRadius = x1 },
      _9772: (x0,x1) => { x0.borderRight = x1 },
      _9790: (x0,x1) => { x0.borderTop = x1 },
      _9806: (x0,x1) => { x0.bottom = x1 },
      _9810: (x0,x1) => { x0.boxShadow = x1 },
      _9822: (x0,x1) => { x0.boxSizing = x1 },
      _9850: (x0,x1) => { x0.color = x1 },
      _9922: (x0,x1) => { x0.cursor = x1 },
      _9931: x0 => x0.display,
      _9932: (x0,x1) => { x0.display = x1 },
      _9964: (x0,x1) => { x0.flex = x1 },
      _9968: (x0,x1) => { x0.flexDirection = x1 },
      _9972: (x0,x1) => { x0.flexGrow = x1 },
      _9976: (x0,x1) => { x0.flexWrap = x1 },
      _9996: (x0,x1) => { x0.fontFamily = x1 },
      _10008: (x0,x1) => { x0.fontSize = x1 },
      _10044: (x0,x1) => { x0.fontWeight = x1 },
      _10054: (x0,x1) => { x0.gap = x1 },
      _10090: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10096: (x0,x1) => { x0.height = x1 },
      _10128: (x0,x1) => { x0.inset = x1 },
      _10146: (x0,x1) => { x0.justifyContent = x1 },
      _10152: (x0,x1) => { x0.left = x1 },
      _10154: (x0,x1) => { x0.letterSpacing = x1 },
      _10164: (x0,x1) => { x0.lineHeight = x1 },
      _10174: (x0,x1) => { x0.listStyle = x1 },
      _10180: (x0,x1) => { x0.listStyleType = x1 },
      _10182: (x0,x1) => { x0.margin = x1 },
      _10190: (x0,x1) => { x0.marginBottom = x1 },
      _10200: (x0,x1) => { x0.marginLeft = x1 },
      _10202: (x0,x1) => { x0.marginRight = x1 },
      _10204: (x0,x1) => { x0.marginTop = x1 },
      _10262: (x0,x1) => { x0.maxHeight = x1 },
      _10268: (x0,x1) => { x0.maxWidth = x1 },
      _10272: (x0,x1) => { x0.minHeight = x1 },
      _10278: (x0,x1) => { x0.minWidth = x1 },
      _10290: (x0,x1) => { x0.objectFit = x1 },
      _10308: (x0,x1) => { x0.opacity = x1 },
      _10324: (x0,x1) => { x0.overflow = x1 },
      _10358: (x0,x1) => { x0.overflowY = x1 },
      _10372: (x0,x1) => { x0.padding = x1 },
      _10380: (x0,x1) => { x0.paddingBottom = x1 },
      _10392: (x0,x1) => { x0.paddingTop = x1 },
      _10410: (x0,x1) => { x0.perspective = x1 },
      _10412: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10420: (x0,x1) => { x0.pointerEvents = x1 },
      _10422: (x0,x1) => { x0.position = x1 },
      _10452: (x0,x1) => { x0.right = x1 },
      _10632: (x0,x1) => { x0.textAlign = x1 },
      _10648: (x0,x1) => { x0.textDecoration = x1 },
      _10700: (x0,x1) => { x0.textTransform = x1 },
      _10714: (x0,x1) => { x0.top = x1 },
      _10718: (x0,x1) => { x0.transform = x1 },
      _10722: (x0,x1) => { x0.transformOrigin = x1 },
      _10724: (x0,x1) => { x0.transformStyle = x1 },
      _10726: (x0,x1) => { x0.transition = x1 },
      _10742: (x0,x1) => { x0.userSelect = x1 },
      _10778: (x0,x1) => { x0.whiteSpace = x1 },
      _10786: (x0,x1) => { x0.width = x1 },
      _10814: (x0,x1) => { x0.zIndex = x1 },
      _11494: x0 => x0.left,
      _11501: x0 => x0.width,
      _11503: x0 => x0.height,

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
