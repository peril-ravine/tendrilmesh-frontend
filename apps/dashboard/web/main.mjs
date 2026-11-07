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
      _283: (x0,x1,x2) => x0.prompt(x1,x2),
      _284: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._284(f,arguments.length,x0) }),
      _285: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._285(f,arguments.length,x0) }),
      _286: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._286(f,arguments.length,x0) }),
      _287: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._287(f,arguments.length,x0) }),
      _288: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._288(f,arguments.length,x0) }),
      _289: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._289(f,arguments.length,x0) }),
      _290: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._290(f,arguments.length,x0) }),
      _291: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._291(f,arguments.length,x0) }),
      _292: (x0,x1) => x0.item(x1),
      _293: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._293(f,arguments.length,x0) }),
      _294: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._294(f,arguments.length,x0) }),
      _295: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._295(f,arguments.length,x0) }),
      _296: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._296(f,arguments.length,x0) }),
      _297: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._297(f,arguments.length,x0) }),
      _298: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._298(f,arguments.length,x0) }),
      _299: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._299(f,arguments.length,x0) }),
      _300: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._300(f,arguments.length,x0) }),
      _301: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._301(f,arguments.length,x0) }),
      _302: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._302(f,arguments.length,x0) }),
      _303: (x0,x1) => x0.contains(x1),
      _304: (x0,x1) => x0.remove(x1),
      _305: (x0,x1) => x0.add(x1),
      _306: x0 => x0.click(),
      _307: (x0,x1) => x0.getElementById(x1),
      _308: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._308(f,arguments.length,x0) }),
      _309: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._309(f,arguments.length,x0) }),
      _310: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _311: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._311(f,arguments.length,x0) }),
      _312: (x0,x1) => x0.removeChild(x1),
      _313: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._313(f,arguments.length,x0) }),
      _314: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._314(f,arguments.length,x0) }),
      _315: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._315(f,arguments.length,x0) }),
      _316: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._316(f,arguments.length,x0) }),
      _317: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._317(f,arguments.length,x0) }),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._320(f,arguments.length,x0) }),
      _321: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._321(f,arguments.length,x0) }),
      _322: (x0,x1) => x0.prompt(x1),
      _323: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._323(f,arguments.length,x0) }),
      _324: x0 => new MessageEvent(x0),
      _325: (x0,x1) => x0.dispatchEvent(x1),
      _326: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._326(f,arguments.length,x0) }),
      _327: x0 => new BroadcastChannel(x0),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: (x0,x1) => x0.postMessage(x1),
      _330: x0 => x0.close(),
      _331: (x0,x1) => x0.getAttribute(x1),
      _332: (x0,x1,x2) => x0.setProperty(x1,x2),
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
      _355: (x0,x1) => x0.item(x1),
      _356: x0 => x0.reset(),
      _357: x0 => x0.play(),
      _358: x0 => x0.pause(),
      _359: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._359(f,arguments.length,x0) }),
      _360: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._360(f,arguments.length,x0) }),
      _361: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._361(f,arguments.length,x0) }),
      _362: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._362(f,arguments.length,x0) }),
      _363: (x0,x1) => x0.toggle(x1),
      _364: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._364(f,arguments.length,x0) }),
      _365: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._365(f,arguments.length,x0) }),
      _366: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._366(f,arguments.length,x0) }),
      _367: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._367(f,arguments.length,x0) }),
      _368: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._368(f,arguments.length,x0) }),
      _369: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._369(f,arguments.length,x0) }),
      _370: (x0,x1,x2) => x0.toggle(x1,x2),
      _371: x0 => x0.scrollIntoView(),
      _372: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._372(f,arguments.length,x0) }),
      _373: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._373(f,arguments.length,x0) }),
      _374: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._374(f,arguments.length,x0) }),
      _375: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._375(f,arguments.length,x0) }),
      _376: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._376(f,arguments.length,x0) }),
      _377: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._377(f,arguments.length,x0) }),
      _378: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._378(f,arguments.length,x0) }),
      _379: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._379(f,arguments.length,x0) }),
      _380: x0 => x0.getBoundingClientRect(),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._382(f,arguments.length,x0) }),
      _383: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._383(f,arguments.length,x0) }),
      _384: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._384(f,arguments.length,x0) }),
      _385: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._385(f,arguments.length,x0) }),
      _386: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._386(f,arguments.length,x0) }),
      _387: (x0,x1,x2) => x0.setItem(x1,x2),
      _388: (x0,x1) => x0.getItem(x1),
      _389: (x0,x1) => x0.removeItem(x1),
      _390: (x0,x1,x2) => x0.open(x1,x2),
      _391: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._391(f,arguments.length,x0) }),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: () => new FormData(),
      _394: (x0,x1,x2) => x0.append(x1,x2),
      _395: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._395(f,arguments.length,x0) }),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
      _399: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._399(f,arguments.length,x0) }),
      _400: o => o instanceof Array,
      _406: (a, s) => a.join(s),
      _410: a => a.length,
      _412: (a, i) => a[i],
      _415: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _418: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _419: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _420: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _421: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _422: o => o instanceof Uint8ClampedArray,
      _423: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _424: o => o instanceof Uint16Array,
      _425: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _426: o => o instanceof Int16Array,
      _427: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _428: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _429: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _430: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _431: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _434: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _435: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _436: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _437: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _438: (a, i) => a.push(i),
      _439: (t, s) => t.set(s),
      _441: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _443: o => o.buffer,
      _444: o => o.byteOffset,
      _445: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _446: (b, o) => new DataView(b, o),
      _447: (b, o, l) => new DataView(b, o, l),
      _448: Function.prototype.call.bind(DataView.prototype.getUint8),
      _449: Function.prototype.call.bind(DataView.prototype.setUint8),
      _450: Function.prototype.call.bind(DataView.prototype.getInt8),
      _451: Function.prototype.call.bind(DataView.prototype.setInt8),
      _452: Function.prototype.call.bind(DataView.prototype.getUint16),
      _453: Function.prototype.call.bind(DataView.prototype.setUint16),
      _454: Function.prototype.call.bind(DataView.prototype.getInt16),
      _455: Function.prototype.call.bind(DataView.prototype.setInt16),
      _456: Function.prototype.call.bind(DataView.prototype.getUint32),
      _457: Function.prototype.call.bind(DataView.prototype.setUint32),
      _458: Function.prototype.call.bind(DataView.prototype.getInt32),
      _459: Function.prototype.call.bind(DataView.prototype.setInt32),
      _464: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _465: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _466: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _467: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _468: Function.prototype.call.bind(Number.prototype.toString),
      _469: Function.prototype.call.bind(BigInt.prototype.toString),
      _470: Function.prototype.call.bind(Number.prototype.toString),
      _509: (x0,x1) => { x0.onerror = x1 },
      _511: (x0,x1) => { x0.onload = x1 },
      _528: x0 => x0.status,
      _533: x0 => x0.responseText,
      _577: (x0,x1) => { x0.title = x1 },
      _592: (x0,x1) => { x0.draggable = x1 },
      _598: (x0,x1) => { x0.innerText = x1 },
      _606: x0 => x0.offsetWidth,
      _607: x0 => x0.offsetHeight,
      _608: x0 => x0.style,
      _805: x0 => x0.dataset,
      _813: (x0,x1,x2) => { x0[x1] = x2 },
      _861: x0 => x0.content,
      _965: (x0,x1) => { x0.target = x1 },
      _992: (x0,x1) => { x0.href = x1 },
      _1038: (x0,x1) => { x0.alt = x1 },
      _1040: (x0,x1) => { x0.src = x1 },
      _1085: (x0,x1) => { x0.src = x1 },
      _1092: (x0,x1) => { x0.allow = x1 },
      _1214: (x0,x1) => { x0.src = x1 },
      _1229: x0 => x0.paused,
      _1244: (x0,x1) => { x0.controls = x1 },
      _1464: (x0,x1) => { x0.colSpan = x1 },
      _1518: x0 => x0.elements,
      _1522: (x0,x1) => { x0.htmlFor = x1 },
      _1534: (x0,x1) => { x0.accept = x1 },
      _1541: x0 => x0.checked,
      _1542: (x0,x1) => { x0.checked = x1 },
      _1548: x0 => x0.files,
      _1575: x0 => x0.name,
      _1576: (x0,x1) => { x0.name = x1 },
      _1580: (x0,x1) => { x0.placeholder = x1 },
      _1584: (x0,x1) => { x0.required = x1 },
      _1591: x0 => x0.type,
      _1592: (x0,x1) => { x0.type = x1 },
      _1595: x0 => x0.value,
      _1596: (x0,x1) => { x0.value = x1 },
      _1630: (x0,x1) => { x0.disabled = x1 },
      _1645: (x0,x1) => { x0.type = x1 },
      _1685: x0 => x0.value,
      _1686: (x0,x1) => { x0.value = x1 },
      _1704: (x0,x1) => { x0.selected = x1 },
      _1706: (x0,x1) => { x0.value = x1 },
      _1708: (x0,x1) => { x0.text = x1 },
      _1726: (x0,x1) => { x0.maxLength = x1 },
      _1729: x0 => x0.name,
      _1732: (x0,x1) => { x0.placeholder = x1 },
      _1738: (x0,x1) => { x0.rows = x1 },
      _1744: x0 => x0.value,
      _1745: (x0,x1) => { x0.value = x1 },
      _1887: x0 => x0.width,
      _1888: (x0,x1) => { x0.width = x1 },
      _1889: x0 => x0.height,
      _1890: (x0,x1) => { x0.height = x1 },
      _1945: (x0,x1) => { x0.strokeStyle = x1 },
      _1947: (x0,x1) => { x0.fillStyle = x1 },
      _1959: (x0,x1) => { x0.lineWidth = x1 },
      _1961: (x0,x1) => { x0.lineCap = x1 },
      _2278: (x0,x1) => { x0.dropEffect = x1 },
      _2280: (x0,x1) => { x0.effectAllowed = x1 },
      _2295: x0 => x0.dataTransfer,
      _2299: () => globalThis.window,
      _2339: x0 => x0.location,
      _2364: x0 => x0.innerWidth,
      _2622: x0 => x0.localStorage,
      _2631: (x0,x1) => { x0.href = x1 },
      _2637: x0 => x0.hostname,
      _2641: x0 => x0.pathname,
      _2798: x0 => x0.data,
      _2845: (x0,x1) => { x0.onmessage = x1 },
      _3170: x0 => x0.readyState,
      _3179: x0 => x0.protocol,
      _3183: (x0,x1) => { x0.binaryType = x1 },
      _3186: x0 => x0.code,
      _3187: x0 => x0.reason,
      _4855: x0 => x0.target,
      _4904: x0 => x0.length,
      _4906: x0 => x0.length,
      _4950: x0 => x0.parentNode,
      _4953: x0 => x0.firstChild,
      _4960: (x0,x1) => { x0.textContent = x1 },
      _4964: () => globalThis.document,
      _5024: x0 => x0.documentElement,
      _5042: (x0,x1) => { x0.title = x1 },
      _5045: x0 => x0.body,
      _5377: (x0,x1) => { x0.id = x1 },
      _5379: (x0,x1) => { x0.className = x1 },
      _5380: x0 => x0.classList,
      _5387: (x0,x1) => { x0.scrollTop = x1 },
      _5391: x0 => x0.scrollHeight,
      _5401: (x0,x1) => { x0.innerHTML = x1 },
      _5404: x0 => x0.children,
      _5406: x0 => x0.lastElementChild,
      _6919: x0 => x0.length,
      _9457: (x0,x1) => { x0.alignItems = x1 },
      _9503: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9505: (x0,x1) => { x0.background = x1 },
      _9513: (x0,x1) => { x0.backgroundColor = x1 },
      _9515: (x0,x1) => { x0.backgroundImage = x1 },
      _9519: (x0,x1) => { x0.backgroundPosition = x1 },
      _9531: (x0,x1) => { x0.backgroundSize = x1 },
      _9559: (x0,x1) => { x0.border = x1 },
      _9589: (x0,x1) => { x0.borderBottom = x1 },
      _9663: (x0,x1) => { x0.borderLeft = x1 },
      _9675: (x0,x1) => { x0.borderRadius = x1 },
      _9677: (x0,x1) => { x0.borderRight = x1 },
      _9695: (x0,x1) => { x0.borderTop = x1 },
      _9711: (x0,x1) => { x0.bottom = x1 },
      _9715: (x0,x1) => { x0.boxShadow = x1 },
      _9727: (x0,x1) => { x0.boxSizing = x1 },
      _9755: (x0,x1) => { x0.color = x1 },
      _9827: (x0,x1) => { x0.cursor = x1 },
      _9836: x0 => x0.display,
      _9837: (x0,x1) => { x0.display = x1 },
      _9869: (x0,x1) => { x0.flex = x1 },
      _9873: (x0,x1) => { x0.flexDirection = x1 },
      _9877: (x0,x1) => { x0.flexGrow = x1 },
      _9881: (x0,x1) => { x0.flexWrap = x1 },
      _9901: (x0,x1) => { x0.fontFamily = x1 },
      _9913: (x0,x1) => { x0.fontSize = x1 },
      _9949: (x0,x1) => { x0.fontWeight = x1 },
      _9959: (x0,x1) => { x0.gap = x1 },
      _9995: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10001: (x0,x1) => { x0.height = x1 },
      _10033: (x0,x1) => { x0.inset = x1 },
      _10051: (x0,x1) => { x0.justifyContent = x1 },
      _10057: (x0,x1) => { x0.left = x1 },
      _10059: (x0,x1) => { x0.letterSpacing = x1 },
      _10069: (x0,x1) => { x0.lineHeight = x1 },
      _10079: (x0,x1) => { x0.listStyle = x1 },
      _10085: (x0,x1) => { x0.listStyleType = x1 },
      _10087: (x0,x1) => { x0.margin = x1 },
      _10095: (x0,x1) => { x0.marginBottom = x1 },
      _10105: (x0,x1) => { x0.marginLeft = x1 },
      _10107: (x0,x1) => { x0.marginRight = x1 },
      _10109: (x0,x1) => { x0.marginTop = x1 },
      _10167: (x0,x1) => { x0.maxHeight = x1 },
      _10173: (x0,x1) => { x0.maxWidth = x1 },
      _10177: (x0,x1) => { x0.minHeight = x1 },
      _10183: (x0,x1) => { x0.minWidth = x1 },
      _10195: (x0,x1) => { x0.objectFit = x1 },
      _10229: (x0,x1) => { x0.overflow = x1 },
      _10263: (x0,x1) => { x0.overflowY = x1 },
      _10277: (x0,x1) => { x0.padding = x1 },
      _10285: (x0,x1) => { x0.paddingBottom = x1 },
      _10297: (x0,x1) => { x0.paddingTop = x1 },
      _10315: (x0,x1) => { x0.perspective = x1 },
      _10317: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10325: (x0,x1) => { x0.pointerEvents = x1 },
      _10327: (x0,x1) => { x0.position = x1 },
      _10357: (x0,x1) => { x0.right = x1 },
      _10537: (x0,x1) => { x0.textAlign = x1 },
      _10553: (x0,x1) => { x0.textDecoration = x1 },
      _10605: (x0,x1) => { x0.textTransform = x1 },
      _10619: (x0,x1) => { x0.top = x1 },
      _10623: (x0,x1) => { x0.transform = x1 },
      _10627: (x0,x1) => { x0.transformOrigin = x1 },
      _10629: (x0,x1) => { x0.transformStyle = x1 },
      _10631: (x0,x1) => { x0.transition = x1 },
      _10647: (x0,x1) => { x0.userSelect = x1 },
      _10683: (x0,x1) => { x0.whiteSpace = x1 },
      _10691: (x0,x1) => { x0.width = x1 },
      _10719: (x0,x1) => { x0.zIndex = x1 },
      _11406: x0 => x0.width,
      _11408: x0 => x0.height,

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
