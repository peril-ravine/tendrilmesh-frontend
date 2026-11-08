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
      _282: x0 => new MessageEvent(x0),
      _283: (x0,x1) => x0.dispatchEvent(x1),
      _284: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._284(f,arguments.length,x0) }),
      _285: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._285(f,arguments.length,x0) }),
      _286: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._286(f,arguments.length,x0) }),
      _287: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._287(f,arguments.length,x0) }),
      _288: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._288(f,arguments.length,x0) }),
      _289: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._289(f,arguments.length,x0) }),
      _290: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._290(f,arguments.length,x0) }),
      _291: (x0,x1,x2) => x0.prompt(x1,x2),
      _292: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._292(f,arguments.length,x0) }),
      _293: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._293(f,arguments.length,x0) }),
      _294: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._294(f,arguments.length,x0) }),
      _295: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._295(f,arguments.length,x0) }),
      _296: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._296(f,arguments.length,x0) }),
      _297: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._297(f,arguments.length,x0) }),
      _298: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._298(f,arguments.length,x0) }),
      _299: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._299(f,arguments.length,x0) }),
      _300: (x0,x1) => x0.item(x1),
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
      _311: (x0,x1) => x0.contains(x1),
      _312: (x0,x1) => x0.remove(x1),
      _313: (x0,x1) => x0.add(x1),
      _314: x0 => x0.click(),
      _315: (x0,x1) => x0.getElementById(x1),
      _316: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._316(f,arguments.length,x0) }),
      _317: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._317(f,arguments.length,x0) }),
      _318: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (x0,x1) => x0.removeChild(x1),
      _321: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._321(f,arguments.length,x0) }),
      _322: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._322(f,arguments.length,x0) }),
      _323: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._323(f,arguments.length,x0) }),
      _324: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._324(f,arguments.length,x0) }),
      _325: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._325(f,arguments.length,x0) }),
      _326: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._326(f,arguments.length,x0) }),
      _327: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._327(f,arguments.length,x0) }),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._329(f,arguments.length,x0) }),
      _330: (x0,x1) => x0.prompt(x1),
      _331: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._331(f,arguments.length,x0) }),
      _332: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._332(f,arguments.length,x0) }),
      _333: x0 => new BroadcastChannel(x0),
      _334: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._334(f,arguments.length,x0) }),
      _335: (x0,x1) => x0.postMessage(x1),
      _336: x0 => x0.close(),
      _337: (x0,x1) => x0.getAttribute(x1),
      _338: (x0,x1) => x0.querySelectorAll(x1),
      _339: (x0,x1,x2) => x0.setProperty(x1,x2),
      _340: (x0,x1) => x0.getContext(x1),
      _341: x0 => x0.save(),
      _342: x0 => x0.beginPath(),
      _343: (x0,x1,x2) => x0.moveTo(x1,x2),
      _344: (x0,x1,x2) => x0.lineTo(x1,x2),
      _345: x0 => x0.stroke(),
      _346: x0 => x0.restore(),
      _347: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _348: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._348(f,arguments.length,x0) }),
      _349: (x0,x1) => x0.requestAnimationFrame(x1),
      _350: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _351: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _352: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._352(f,arguments.length,x0) }),
      _353: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._353(f,arguments.length,x0) }),
      _354: (x0,x1,x2) => x0.translate(x1,x2),
      _355: (x0,x1) => x0.rotate(x1),
      _356: x0 => x0.fill(),
      _358: (module,f) => finalizeWrapper(f, function() { return module.exports._358(f,arguments.length) }),
      _359: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _360: (module,f) => finalizeWrapper(f, function() { return module.exports._360(f,arguments.length) }),
      _361: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _362: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._362(f,arguments.length,x0) }),
      _363: (x0,x1,x2) => x0.scale(x1,x2),
      _364: x0 => x0.play(),
      _365: x0 => x0.pause(),
      _366: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._366(f,arguments.length,x0) }),
      _367: x0 => x0.getBoundingClientRect(),
      _368: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._368(f,arguments.length,x0) }),
      _369: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._369(f,arguments.length,x0) }),
      _370: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._370(f,arguments.length,x0) }),
      _371: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._371(f,arguments.length,x0) }),
      _372: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._372(f,arguments.length,x0) }),
      _373: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._373(f,arguments.length,x0) }),
      _374: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._374(f,arguments.length,x0) }),
      _375: (x0,x1) => x0.namedItem(x1),
      _376: x0 => x0.reset(),
      _377: (x0,x1) => x0.createTextNode(x1),
      _378: (x0,x1) => x0.item(x1),
      _379: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _380: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._380(f,arguments.length,x0) }),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._382(f,arguments.length,x0) }),
      _383: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._383(f,arguments.length,x0) }),
      _384: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._384(f,arguments.length,x0) }),
      _385: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._385(f,arguments.length,x0) }),
      _386: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._386(f,arguments.length,x0) }),
      _387: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._387(f,arguments.length,x0) }),
      _388: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._388(f,arguments.length,x0) }),
      _389: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._389(f,arguments.length,x0) }),
      _390: (x0,x1,x2) => x0.toggle(x1,x2),
      _391: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._391(f,arguments.length,x0) }),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._393(f,arguments.length,x0) }),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: x0 => x0.scrollIntoView(),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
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
      _407: (x0,x1) => x0.toggle(x1),
      _408: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._408(f,arguments.length,x0) }),
      _409: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._409(f,arguments.length,x0) }),
      _410: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._410(f,arguments.length,x0) }),
      _411: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._411(f,arguments.length,x0) }),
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
      _423: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._423(f,arguments.length,x0) }),
      _424: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._424(f,arguments.length,x0) }),
      _425: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._425(f,arguments.length,x0) }),
      _426: (x0,x1,x2) => x0.setItem(x1,x2),
      _427: (x0,x1) => x0.getItem(x1),
      _428: (x0,x1) => x0.removeItem(x1),
      _429: (x0,x1,x2) => x0.open(x1,x2),
      _430: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._430(f,arguments.length,x0) }),
      _431: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._431(f,arguments.length,x0) }),
      _432: () => new FormData(),
      _433: (x0,x1,x2) => x0.append(x1,x2),
      _434: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._434(f,arguments.length,x0) }),
      _435: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._435(f,arguments.length,x0) }),
      _438: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._438(f,arguments.length,x0) }),
      _439: o => o instanceof Array,
      _445: (a, s) => a.join(s),
      _449: a => a.length,
      _451: (a, i) => a[i],
      _454: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _457: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _458: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _459: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _460: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _461: o => o instanceof Uint8ClampedArray,
      _462: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _463: o => o instanceof Uint16Array,
      _464: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _465: o => o instanceof Int16Array,
      _466: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _467: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _468: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _469: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _470: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _473: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _474: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _475: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _476: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _477: (a, i) => a.push(i),
      _478: (t, s) => t.set(s),
      _480: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _482: o => o.buffer,
      _483: o => o.byteOffset,
      _484: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _485: (b, o) => new DataView(b, o),
      _486: (b, o, l) => new DataView(b, o, l),
      _487: Function.prototype.call.bind(DataView.prototype.getUint8),
      _488: Function.prototype.call.bind(DataView.prototype.setUint8),
      _489: Function.prototype.call.bind(DataView.prototype.getInt8),
      _490: Function.prototype.call.bind(DataView.prototype.setInt8),
      _491: Function.prototype.call.bind(DataView.prototype.getUint16),
      _492: Function.prototype.call.bind(DataView.prototype.setUint16),
      _493: Function.prototype.call.bind(DataView.prototype.getInt16),
      _494: Function.prototype.call.bind(DataView.prototype.setInt16),
      _495: Function.prototype.call.bind(DataView.prototype.getUint32),
      _496: Function.prototype.call.bind(DataView.prototype.setUint32),
      _497: Function.prototype.call.bind(DataView.prototype.getInt32),
      _498: Function.prototype.call.bind(DataView.prototype.setInt32),
      _503: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _504: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _505: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _506: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _507: Function.prototype.call.bind(Number.prototype.toString),
      _508: Function.prototype.call.bind(BigInt.prototype.toString),
      _509: Function.prototype.call.bind(Number.prototype.toString),
      _510: (d, digits) => d.toFixed(digits),
      _548: (x0,x1) => { x0.onerror = x1 },
      _550: (x0,x1) => { x0.onload = x1 },
      _567: x0 => x0.status,
      _572: x0 => x0.responseText,
      _615: (x0,x1) => { x0.title = x1 },
      _630: (x0,x1) => { x0.draggable = x1 },
      _636: (x0,x1) => { x0.innerText = x1 },
      _644: x0 => x0.offsetWidth,
      _645: x0 => x0.offsetHeight,
      _646: x0 => x0.style,
      _843: x0 => x0.dataset,
      _851: (x0,x1,x2) => { x0[x1] = x2 },
      _899: x0 => x0.content,
      _1003: (x0,x1) => { x0.target = x1 },
      _1030: (x0,x1) => { x0.href = x1 },
      _1076: (x0,x1) => { x0.alt = x1 },
      _1078: (x0,x1) => { x0.src = x1 },
      _1102: (x0,x1) => { x0.loading = x1 },
      _1123: (x0,x1) => { x0.src = x1 },
      _1130: (x0,x1) => { x0.allow = x1 },
      _1252: (x0,x1) => { x0.src = x1 },
      _1260: (x0,x1) => { x0.preload = x1 },
      _1264: x0 => x0.currentTime,
      _1265: (x0,x1) => { x0.currentTime = x1 },
      _1266: x0 => x0.duration,
      _1267: x0 => x0.paused,
      _1282: (x0,x1) => { x0.controls = x1 },
      _1502: (x0,x1) => { x0.colSpan = x1 },
      _1556: x0 => x0.elements,
      _1560: (x0,x1) => { x0.htmlFor = x1 },
      _1572: (x0,x1) => { x0.accept = x1 },
      _1579: x0 => x0.checked,
      _1580: (x0,x1) => { x0.checked = x1 },
      _1586: x0 => x0.files,
      _1608: (x0,x1) => { x0.min = x1 },
      _1613: x0 => x0.name,
      _1614: (x0,x1) => { x0.name = x1 },
      _1618: (x0,x1) => { x0.placeholder = x1 },
      _1622: (x0,x1) => { x0.required = x1 },
      _1628: (x0,x1) => { x0.step = x1 },
      _1629: x0 => x0.type,
      _1630: (x0,x1) => { x0.type = x1 },
      _1633: x0 => x0.value,
      _1634: (x0,x1) => { x0.value = x1 },
      _1668: (x0,x1) => { x0.disabled = x1 },
      _1683: (x0,x1) => { x0.type = x1 },
      _1723: x0 => x0.value,
      _1724: (x0,x1) => { x0.value = x1 },
      _1742: (x0,x1) => { x0.selected = x1 },
      _1744: (x0,x1) => { x0.value = x1 },
      _1746: (x0,x1) => { x0.text = x1 },
      _1764: (x0,x1) => { x0.maxLength = x1 },
      _1767: x0 => x0.name,
      _1768: (x0,x1) => { x0.name = x1 },
      _1770: (x0,x1) => { x0.placeholder = x1 },
      _1774: (x0,x1) => { x0.required = x1 },
      _1776: (x0,x1) => { x0.rows = x1 },
      _1782: x0 => x0.value,
      _1783: (x0,x1) => { x0.value = x1 },
      _1925: x0 => x0.width,
      _1926: (x0,x1) => { x0.width = x1 },
      _1927: x0 => x0.height,
      _1928: (x0,x1) => { x0.height = x1 },
      _1982: (x0,x1) => { x0.strokeStyle = x1 },
      _1984: (x0,x1) => { x0.fillStyle = x1 },
      _1996: (x0,x1) => { x0.lineWidth = x1 },
      _1998: (x0,x1) => { x0.lineCap = x1 },
      _2315: (x0,x1) => { x0.dropEffect = x1 },
      _2317: (x0,x1) => { x0.effectAllowed = x1 },
      _2332: x0 => x0.dataTransfer,
      _2336: () => globalThis.window,
      _2376: x0 => x0.location,
      _2401: x0 => x0.innerWidth,
      _2411: x0 => x0.devicePixelRatio,
      _2659: x0 => x0.localStorage,
      _2668: (x0,x1) => { x0.href = x1 },
      _2674: x0 => x0.hostname,
      _2678: x0 => x0.pathname,
      _2835: x0 => x0.data,
      _2882: (x0,x1) => { x0.onmessage = x1 },
      _3207: x0 => x0.readyState,
      _3216: x0 => x0.protocol,
      _3220: (x0,x1) => { x0.binaryType = x1 },
      _3223: x0 => x0.code,
      _3224: x0 => x0.reason,
      _4892: x0 => x0.target,
      _4941: x0 => x0.length,
      _4943: x0 => x0.length,
      _4987: x0 => x0.parentNode,
      _4990: x0 => x0.firstChild,
      _4997: (x0,x1) => { x0.textContent = x1 },
      _5001: () => globalThis.document,
      _5059: x0 => x0.documentElement,
      _5077: (x0,x1) => { x0.title = x1 },
      _5080: x0 => x0.body,
      _5412: (x0,x1) => { x0.id = x1 },
      _5414: (x0,x1) => { x0.className = x1 },
      _5415: x0 => x0.classList,
      _5422: (x0,x1) => { x0.scrollTop = x1 },
      _5426: x0 => x0.scrollHeight,
      _5429: x0 => x0.clientWidth,
      _5430: x0 => x0.clientHeight,
      _5436: (x0,x1) => { x0.innerHTML = x1 },
      _5439: x0 => x0.children,
      _5441: x0 => x0.lastElementChild,
      _5742: x0 => x0.clientX,
      _5841: x0 => x0.key,
      _6954: x0 => x0.length,
      _9492: (x0,x1) => { x0.alignItems = x1 },
      _9538: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9540: (x0,x1) => { x0.background = x1 },
      _9548: (x0,x1) => { x0.backgroundColor = x1 },
      _9550: (x0,x1) => { x0.backgroundImage = x1 },
      _9554: (x0,x1) => { x0.backgroundPosition = x1 },
      _9566: (x0,x1) => { x0.backgroundSize = x1 },
      _9594: (x0,x1) => { x0.border = x1 },
      _9624: (x0,x1) => { x0.borderBottom = x1 },
      _9698: (x0,x1) => { x0.borderLeft = x1 },
      _9710: (x0,x1) => { x0.borderRadius = x1 },
      _9712: (x0,x1) => { x0.borderRight = x1 },
      _9730: (x0,x1) => { x0.borderTop = x1 },
      _9746: (x0,x1) => { x0.bottom = x1 },
      _9750: (x0,x1) => { x0.boxShadow = x1 },
      _9762: (x0,x1) => { x0.boxSizing = x1 },
      _9790: (x0,x1) => { x0.color = x1 },
      _9862: (x0,x1) => { x0.cursor = x1 },
      _9871: x0 => x0.display,
      _9872: (x0,x1) => { x0.display = x1 },
      _9904: (x0,x1) => { x0.flex = x1 },
      _9908: (x0,x1) => { x0.flexDirection = x1 },
      _9912: (x0,x1) => { x0.flexGrow = x1 },
      _9916: (x0,x1) => { x0.flexWrap = x1 },
      _9936: (x0,x1) => { x0.fontFamily = x1 },
      _9948: (x0,x1) => { x0.fontSize = x1 },
      _9984: (x0,x1) => { x0.fontWeight = x1 },
      _9994: (x0,x1) => { x0.gap = x1 },
      _10030: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10036: (x0,x1) => { x0.height = x1 },
      _10068: (x0,x1) => { x0.inset = x1 },
      _10086: (x0,x1) => { x0.justifyContent = x1 },
      _10092: (x0,x1) => { x0.left = x1 },
      _10094: (x0,x1) => { x0.letterSpacing = x1 },
      _10104: (x0,x1) => { x0.lineHeight = x1 },
      _10114: (x0,x1) => { x0.listStyle = x1 },
      _10120: (x0,x1) => { x0.listStyleType = x1 },
      _10122: (x0,x1) => { x0.margin = x1 },
      _10130: (x0,x1) => { x0.marginBottom = x1 },
      _10140: (x0,x1) => { x0.marginLeft = x1 },
      _10142: (x0,x1) => { x0.marginRight = x1 },
      _10144: (x0,x1) => { x0.marginTop = x1 },
      _10202: (x0,x1) => { x0.maxHeight = x1 },
      _10208: (x0,x1) => { x0.maxWidth = x1 },
      _10212: (x0,x1) => { x0.minHeight = x1 },
      _10218: (x0,x1) => { x0.minWidth = x1 },
      _10230: (x0,x1) => { x0.objectFit = x1 },
      _10264: (x0,x1) => { x0.overflow = x1 },
      _10298: (x0,x1) => { x0.overflowY = x1 },
      _10312: (x0,x1) => { x0.padding = x1 },
      _10320: (x0,x1) => { x0.paddingBottom = x1 },
      _10332: (x0,x1) => { x0.paddingTop = x1 },
      _10350: (x0,x1) => { x0.perspective = x1 },
      _10352: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10360: (x0,x1) => { x0.pointerEvents = x1 },
      _10362: (x0,x1) => { x0.position = x1 },
      _10392: (x0,x1) => { x0.right = x1 },
      _10572: (x0,x1) => { x0.textAlign = x1 },
      _10588: (x0,x1) => { x0.textDecoration = x1 },
      _10640: (x0,x1) => { x0.textTransform = x1 },
      _10654: (x0,x1) => { x0.top = x1 },
      _10658: (x0,x1) => { x0.transform = x1 },
      _10662: (x0,x1) => { x0.transformOrigin = x1 },
      _10664: (x0,x1) => { x0.transformStyle = x1 },
      _10666: (x0,x1) => { x0.transition = x1 },
      _10682: (x0,x1) => { x0.userSelect = x1 },
      _10718: (x0,x1) => { x0.whiteSpace = x1 },
      _10726: (x0,x1) => { x0.width = x1 },
      _10754: (x0,x1) => { x0.zIndex = x1 },
      _11434: x0 => x0.left,
      _11441: x0 => x0.width,
      _11443: x0 => x0.height,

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
