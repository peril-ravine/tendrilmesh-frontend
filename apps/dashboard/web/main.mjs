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
      _292: x0 => new MessageEvent(x0),
      _293: (x0,x1) => x0.dispatchEvent(x1),
      _294: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._294(f,arguments.length,x0) }),
      _295: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._295(f,arguments.length,x0) }),
      _296: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._296(f,arguments.length,x0) }),
      _297: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._297(f,arguments.length,x0) }),
      _298: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._298(f,arguments.length,x0) }),
      _299: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._299(f,arguments.length,x0) }),
      _300: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._300(f,arguments.length,x0) }),
      _301: (x0,x1,x2) => x0.prompt(x1,x2),
      _302: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._302(f,arguments.length,x0) }),
      _303: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._303(f,arguments.length,x0) }),
      _304: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._304(f,arguments.length,x0) }),
      _305: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._305(f,arguments.length,x0) }),
      _306: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._306(f,arguments.length,x0) }),
      _307: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._307(f,arguments.length,x0) }),
      _308: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._308(f,arguments.length,x0) }),
      _309: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._309(f,arguments.length,x0) }),
      _310: (x0,x1) => x0.item(x1),
      _311: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._311(f,arguments.length,x0) }),
      _312: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._312(f,arguments.length,x0) }),
      _313: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._313(f,arguments.length,x0) }),
      _314: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._314(f,arguments.length,x0) }),
      _315: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._315(f,arguments.length,x0) }),
      _316: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._316(f,arguments.length,x0) }),
      _317: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._317(f,arguments.length,x0) }),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._320(f,arguments.length,x0) }),
      _321: (x0,x1) => x0.contains(x1),
      _322: (x0,x1) => x0.remove(x1),
      _323: (x0,x1) => x0.add(x1),
      _324: x0 => x0.click(),
      _325: (x0,x1) => x0.getElementById(x1),
      _326: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._326(f,arguments.length,x0) }),
      _327: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._327(f,arguments.length,x0) }),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: (x0,x1) => x0.removeChild(x1),
      _330: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._330(f,arguments.length,x0) }),
      _331: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._331(f,arguments.length,x0) }),
      _332: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._332(f,arguments.length,x0) }),
      _333: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._333(f,arguments.length,x0) }),
      _334: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._334(f,arguments.length,x0) }),
      _335: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._335(f,arguments.length,x0) }),
      _336: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._336(f,arguments.length,x0) }),
      _337: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._337(f,arguments.length,x0) }),
      _338: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._338(f,arguments.length,x0) }),
      _339: (x0,x1) => x0.prompt(x1),
      _340: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._340(f,arguments.length,x0) }),
      _341: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._341(f,arguments.length,x0) }),
      _342: x0 => new BroadcastChannel(x0),
      _343: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._343(f,arguments.length,x0) }),
      _344: (x0,x1) => x0.postMessage(x1),
      _345: x0 => x0.close(),
      _346: (x0,x1) => x0.getAttribute(x1),
      _347: (x0,x1) => x0.querySelectorAll(x1),
      _348: (x0,x1,x2) => x0.setProperty(x1,x2),
      _349: (x0,x1) => x0.getContext(x1),
      _350: x0 => x0.save(),
      _351: x0 => x0.beginPath(),
      _352: (x0,x1,x2) => x0.moveTo(x1,x2),
      _353: (x0,x1,x2) => x0.lineTo(x1,x2),
      _354: x0 => x0.stroke(),
      _355: x0 => x0.restore(),
      _356: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _357: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._357(f,arguments.length,x0) }),
      _358: (x0,x1) => x0.requestAnimationFrame(x1),
      _359: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _360: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _361: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._361(f,arguments.length,x0) }),
      _362: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._362(f,arguments.length,x0) }),
      _363: (x0,x1,x2) => x0.translate(x1,x2),
      _364: (x0,x1) => x0.rotate(x1),
      _365: x0 => x0.fill(),
      _367: (module,f) => finalizeWrapper(f, function() { return module.exports._367(f,arguments.length) }),
      _368: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _369: (module,f) => finalizeWrapper(f, function() { return module.exports._369(f,arguments.length) }),
      _370: x0 => new CustomEvent(x0),
      _371: (x0,x1) => x0.getItem(x1),
      _372: (x0,x1,x2) => x0.setItem(x1,x2),
      _373: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._373(f,arguments.length,x0) }),
      _374: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._374(f,arguments.length,x0) }),
      _375: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._375(f,arguments.length,x0) }),
      _376: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._376(f,arguments.length,x0) }),
      _377: (x0,x1) => x0.querySelector(x1),
      _378: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._378(f,arguments.length,x0) }),
      _379: (x0,x1) => x0.namedItem(x1),
      _380: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: (x0,x1,x2) => x0.scale(x1,x2),
      _383: x0 => x0.play(),
      _384: x0 => x0.pause(),
      _385: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._385(f,arguments.length,x0) }),
      _386: x0 => x0.getBoundingClientRect(),
      _387: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._387(f,arguments.length,x0) }),
      _388: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._388(f,arguments.length,x0) }),
      _389: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._389(f,arguments.length,x0) }),
      _390: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._390(f,arguments.length,x0) }),
      _391: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._391(f,arguments.length,x0) }),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._393(f,arguments.length,x0) }),
      _394: x0 => x0.reset(),
      _395: (x0,x1) => x0.createTextNode(x1),
      _396: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _397: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._397(f,arguments.length,x0) }),
      _398: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._398(f,arguments.length,x0) }),
      _399: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._399(f,arguments.length,x0) }),
      _400: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._400(f,arguments.length,x0) }),
      _401: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._401(f,arguments.length,x0) }),
      _402: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._402(f,arguments.length,x0) }),
      _403: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._403(f,arguments.length,x0) }),
      _404: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._404(f,arguments.length,x0) }),
      _405: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._405(f,arguments.length,x0) }),
      _406: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._406(f,arguments.length,x0) }),
      _407: (x0,x1,x2) => x0.toggle(x1,x2),
      _408: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._408(f,arguments.length,x0) }),
      _409: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._409(f,arguments.length,x0) }),
      _410: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._410(f,arguments.length,x0) }),
      _411: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._411(f,arguments.length,x0) }),
      _412: x0 => x0.scrollIntoView(),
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
      _423: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._423(f,arguments.length,x0) }),
      _424: (x0,x1) => x0.toggle(x1),
      _425: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._425(f,arguments.length,x0) }),
      _426: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._426(f,arguments.length,x0) }),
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
      _443: (x0,x1) => x0.removeItem(x1),
      _444: (x0,x1,x2) => x0.open(x1,x2),
      _445: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._445(f,arguments.length,x0) }),
      _446: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._446(f,arguments.length,x0) }),
      _447: () => new FormData(),
      _448: (x0,x1,x2) => x0.append(x1,x2),
      _449: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._449(f,arguments.length,x0) }),
      _450: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._450(f,arguments.length,x0) }),
      _453: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._453(f,arguments.length,x0) }),
      _454: o => o instanceof Array,
      _460: (a, s) => a.join(s),
      _464: a => a.length,
      _466: (a, i) => a[i],
      _469: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _472: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _473: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _474: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _475: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _476: o => o instanceof Uint8ClampedArray,
      _477: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _478: o => o instanceof Uint16Array,
      _479: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _480: o => o instanceof Int16Array,
      _481: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _482: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _483: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _484: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _485: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _488: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _489: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _490: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _491: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _492: (a, i) => a.push(i),
      _493: (t, s) => t.set(s),
      _495: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _497: o => o.buffer,
      _498: o => o.byteOffset,
      _499: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _500: (b, o) => new DataView(b, o),
      _501: (b, o, l) => new DataView(b, o, l),
      _502: Function.prototype.call.bind(DataView.prototype.getUint8),
      _503: Function.prototype.call.bind(DataView.prototype.setUint8),
      _504: Function.prototype.call.bind(DataView.prototype.getInt8),
      _505: Function.prototype.call.bind(DataView.prototype.setInt8),
      _506: Function.prototype.call.bind(DataView.prototype.getUint16),
      _507: Function.prototype.call.bind(DataView.prototype.setUint16),
      _508: Function.prototype.call.bind(DataView.prototype.getInt16),
      _509: Function.prototype.call.bind(DataView.prototype.setInt16),
      _510: Function.prototype.call.bind(DataView.prototype.getUint32),
      _511: Function.prototype.call.bind(DataView.prototype.setUint32),
      _512: Function.prototype.call.bind(DataView.prototype.getInt32),
      _513: Function.prototype.call.bind(DataView.prototype.setInt32),
      _518: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _519: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _520: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _521: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _522: Function.prototype.call.bind(Number.prototype.toString),
      _523: Function.prototype.call.bind(BigInt.prototype.toString),
      _524: Function.prototype.call.bind(Number.prototype.toString),
      _525: (d, digits) => d.toFixed(digits),
      _563: (x0,x1) => { x0.onerror = x1 },
      _565: (x0,x1) => { x0.onload = x1 },
      _582: x0 => x0.status,
      _587: x0 => x0.responseText,
      _630: (x0,x1) => { x0.title = x1 },
      _645: (x0,x1) => { x0.draggable = x1 },
      _651: (x0,x1) => { x0.innerText = x1 },
      _659: x0 => x0.offsetWidth,
      _660: x0 => x0.offsetHeight,
      _661: x0 => x0.style,
      _858: x0 => x0.dataset,
      _865: (x0,x1) => x0[x1],
      _866: (x0,x1,x2) => { x0[x1] = x2 },
      _914: x0 => x0.content,
      _1018: (x0,x1) => { x0.target = x1 },
      _1045: (x0,x1) => { x0.href = x1 },
      _1091: (x0,x1) => { x0.alt = x1 },
      _1093: (x0,x1) => { x0.src = x1 },
      _1117: (x0,x1) => { x0.loading = x1 },
      _1138: (x0,x1) => { x0.src = x1 },
      _1145: (x0,x1) => { x0.allow = x1 },
      _1267: (x0,x1) => { x0.src = x1 },
      _1275: (x0,x1) => { x0.preload = x1 },
      _1279: x0 => x0.currentTime,
      _1280: (x0,x1) => { x0.currentTime = x1 },
      _1281: x0 => x0.duration,
      _1282: x0 => x0.paused,
      _1297: (x0,x1) => { x0.controls = x1 },
      _1517: (x0,x1) => { x0.colSpan = x1 },
      _1571: x0 => x0.elements,
      _1575: (x0,x1) => { x0.htmlFor = x1 },
      _1587: (x0,x1) => { x0.accept = x1 },
      _1594: x0 => x0.checked,
      _1595: (x0,x1) => { x0.checked = x1 },
      _1601: x0 => x0.files,
      _1623: (x0,x1) => { x0.min = x1 },
      _1628: x0 => x0.name,
      _1629: (x0,x1) => { x0.name = x1 },
      _1633: (x0,x1) => { x0.placeholder = x1 },
      _1637: (x0,x1) => { x0.required = x1 },
      _1643: (x0,x1) => { x0.step = x1 },
      _1644: x0 => x0.type,
      _1645: (x0,x1) => { x0.type = x1 },
      _1648: x0 => x0.value,
      _1649: (x0,x1) => { x0.value = x1 },
      _1683: (x0,x1) => { x0.disabled = x1 },
      _1698: (x0,x1) => { x0.type = x1 },
      _1738: x0 => x0.value,
      _1739: (x0,x1) => { x0.value = x1 },
      _1757: (x0,x1) => { x0.selected = x1 },
      _1759: (x0,x1) => { x0.value = x1 },
      _1761: (x0,x1) => { x0.text = x1 },
      _1779: (x0,x1) => { x0.maxLength = x1 },
      _1782: x0 => x0.name,
      _1783: (x0,x1) => { x0.name = x1 },
      _1785: (x0,x1) => { x0.placeholder = x1 },
      _1789: (x0,x1) => { x0.required = x1 },
      _1791: (x0,x1) => { x0.rows = x1 },
      _1797: x0 => x0.value,
      _1798: (x0,x1) => { x0.value = x1 },
      _1940: x0 => x0.width,
      _1941: (x0,x1) => { x0.width = x1 },
      _1942: x0 => x0.height,
      _1943: (x0,x1) => { x0.height = x1 },
      _1997: (x0,x1) => { x0.strokeStyle = x1 },
      _1999: (x0,x1) => { x0.fillStyle = x1 },
      _2011: (x0,x1) => { x0.lineWidth = x1 },
      _2013: (x0,x1) => { x0.lineCap = x1 },
      _2330: (x0,x1) => { x0.dropEffect = x1 },
      _2332: (x0,x1) => { x0.effectAllowed = x1 },
      _2347: x0 => x0.dataTransfer,
      _2351: () => globalThis.window,
      _2391: x0 => x0.location,
      _2416: x0 => x0.innerWidth,
      _2426: x0 => x0.devicePixelRatio,
      _2674: x0 => x0.localStorage,
      _2683: (x0,x1) => { x0.href = x1 },
      _2689: x0 => x0.hostname,
      _2693: x0 => x0.pathname,
      _2850: x0 => x0.data,
      _2897: (x0,x1) => { x0.onmessage = x1 },
      _3222: x0 => x0.readyState,
      _3231: x0 => x0.protocol,
      _3235: (x0,x1) => { x0.binaryType = x1 },
      _3238: x0 => x0.code,
      _3239: x0 => x0.reason,
      _4907: x0 => x0.target,
      _4956: x0 => x0.length,
      _4958: x0 => x0.length,
      _5002: x0 => x0.parentNode,
      _5005: x0 => x0.firstChild,
      _5012: (x0,x1) => { x0.textContent = x1 },
      _5016: () => globalThis.document,
      _5074: x0 => x0.documentElement,
      _5092: (x0,x1) => { x0.title = x1 },
      _5095: x0 => x0.body,
      _5426: (x0,x1) => { x0.id = x1 },
      _5428: (x0,x1) => { x0.className = x1 },
      _5429: x0 => x0.classList,
      _5436: (x0,x1) => { x0.scrollTop = x1 },
      _5440: x0 => x0.scrollHeight,
      _5443: x0 => x0.clientWidth,
      _5444: x0 => x0.clientHeight,
      _5450: (x0,x1) => { x0.innerHTML = x1 },
      _5453: x0 => x0.children,
      _5455: x0 => x0.lastElementChild,
      _5756: x0 => x0.clientX,
      _5855: x0 => x0.key,
      _6968: x0 => x0.length,
      _9506: (x0,x1) => { x0.alignItems = x1 },
      _9552: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9554: (x0,x1) => { x0.background = x1 },
      _9562: (x0,x1) => { x0.backgroundColor = x1 },
      _9564: (x0,x1) => { x0.backgroundImage = x1 },
      _9568: (x0,x1) => { x0.backgroundPosition = x1 },
      _9580: (x0,x1) => { x0.backgroundSize = x1 },
      _9608: (x0,x1) => { x0.border = x1 },
      _9638: (x0,x1) => { x0.borderBottom = x1 },
      _9712: (x0,x1) => { x0.borderLeft = x1 },
      _9724: (x0,x1) => { x0.borderRadius = x1 },
      _9726: (x0,x1) => { x0.borderRight = x1 },
      _9744: (x0,x1) => { x0.borderTop = x1 },
      _9760: (x0,x1) => { x0.bottom = x1 },
      _9764: (x0,x1) => { x0.boxShadow = x1 },
      _9776: (x0,x1) => { x0.boxSizing = x1 },
      _9804: (x0,x1) => { x0.color = x1 },
      _9876: (x0,x1) => { x0.cursor = x1 },
      _9885: x0 => x0.display,
      _9886: (x0,x1) => { x0.display = x1 },
      _9918: (x0,x1) => { x0.flex = x1 },
      _9922: (x0,x1) => { x0.flexDirection = x1 },
      _9926: (x0,x1) => { x0.flexGrow = x1 },
      _9930: (x0,x1) => { x0.flexWrap = x1 },
      _9950: (x0,x1) => { x0.fontFamily = x1 },
      _9962: (x0,x1) => { x0.fontSize = x1 },
      _9998: (x0,x1) => { x0.fontWeight = x1 },
      _10008: (x0,x1) => { x0.gap = x1 },
      _10044: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10050: (x0,x1) => { x0.height = x1 },
      _10082: (x0,x1) => { x0.inset = x1 },
      _10100: (x0,x1) => { x0.justifyContent = x1 },
      _10106: (x0,x1) => { x0.left = x1 },
      _10108: (x0,x1) => { x0.letterSpacing = x1 },
      _10118: (x0,x1) => { x0.lineHeight = x1 },
      _10128: (x0,x1) => { x0.listStyle = x1 },
      _10134: (x0,x1) => { x0.listStyleType = x1 },
      _10136: (x0,x1) => { x0.margin = x1 },
      _10144: (x0,x1) => { x0.marginBottom = x1 },
      _10154: (x0,x1) => { x0.marginLeft = x1 },
      _10156: (x0,x1) => { x0.marginRight = x1 },
      _10158: (x0,x1) => { x0.marginTop = x1 },
      _10216: (x0,x1) => { x0.maxHeight = x1 },
      _10222: (x0,x1) => { x0.maxWidth = x1 },
      _10226: (x0,x1) => { x0.minHeight = x1 },
      _10232: (x0,x1) => { x0.minWidth = x1 },
      _10244: (x0,x1) => { x0.objectFit = x1 },
      _10262: (x0,x1) => { x0.opacity = x1 },
      _10278: (x0,x1) => { x0.overflow = x1 },
      _10312: (x0,x1) => { x0.overflowY = x1 },
      _10326: (x0,x1) => { x0.padding = x1 },
      _10334: (x0,x1) => { x0.paddingBottom = x1 },
      _10346: (x0,x1) => { x0.paddingTop = x1 },
      _10364: (x0,x1) => { x0.perspective = x1 },
      _10366: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10374: (x0,x1) => { x0.pointerEvents = x1 },
      _10376: (x0,x1) => { x0.position = x1 },
      _10406: (x0,x1) => { x0.right = x1 },
      _10586: (x0,x1) => { x0.textAlign = x1 },
      _10602: (x0,x1) => { x0.textDecoration = x1 },
      _10654: (x0,x1) => { x0.textTransform = x1 },
      _10668: (x0,x1) => { x0.top = x1 },
      _10672: (x0,x1) => { x0.transform = x1 },
      _10676: (x0,x1) => { x0.transformOrigin = x1 },
      _10678: (x0,x1) => { x0.transformStyle = x1 },
      _10680: (x0,x1) => { x0.transition = x1 },
      _10696: (x0,x1) => { x0.userSelect = x1 },
      _10732: (x0,x1) => { x0.whiteSpace = x1 },
      _10740: (x0,x1) => { x0.width = x1 },
      _10768: (x0,x1) => { x0.zIndex = x1 },
      _11448: x0 => x0.left,
      _11455: x0 => x0.width,
      _11457: x0 => x0.height,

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
