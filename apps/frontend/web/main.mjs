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
      _245: (o, p, v) => o[p] = v,
      _247: (x0,x1) => x0.querySelector(x1),
      _248: (x0,x1) => x0.createElement(x1),
      _249: (x0,x1) => x0.appendChild(x1),
      _250: (x0,x1) => x0.getElementById(x1),
      _251: x0 => x0.remove(),
      _252: (x0,x1) => x0.append(x1),
      _253: (x0,x1) => x0.add(x1),
      _254: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._254(f,arguments.length,x0) }),
      _255: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _256: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._256(f,arguments.length,x0) }),
      _257: (x0,x1) => x0.getContext(x1),
      _258: (x0,x1) => x0.createTextNode(x1),
      _259: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._259(f,arguments.length,x0) }),
      _260: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._260(f,arguments.length,x0) }),
      _261: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._261(f,arguments.length,x0) }),
      _262: x0 => x0.preventDefault(),
      _263: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._263(f,arguments.length,x0) }),
      _264: x0 => x0.now(),
      _265: (x0,x1,x2,x3,x4,x5,x6) => x0.setTransform(x1,x2,x3,x4,x5,x6),
      _266: (x0,x1,x2,x3,x4) => x0.createLinearGradient(x1,x2,x3,x4),
      _267: (x0,x1,x2) => x0.addColorStop(x1,x2),
      _268: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _269: x0 => x0.beginPath(),
      _270: (x0,x1,x2) => x0.moveTo(x1,x2),
      _271: (x0,x1,x2) => x0.lineTo(x1,x2),
      _272: x0 => x0.closePath(),
      _273: x0 => x0.fill(),
      _274: (x0,x1,x2,x3,x4,x5,x6) => x0.createRadialGradient(x1,x2,x3,x4,x5,x6),
      _275: (x0,x1,x2,x3,x4,x5,x6,x7) => x0.ellipse(x1,x2,x3,x4,x5,x6,x7),
      _276: (x0,x1,x2,x3) => x0.fillText(x1,x2,x3),
      _277: (x0,x1) => x0.querySelectorAll(x1),
      _278: (x0,x1) => x0.item(x1),
      _279: (x0,x1) => x0.getAttribute(x1),
      _280: (x0,x1,x2) => x0.toggle(x1,x2),
      _281: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _282: (x0,x1) => x0.closest(x1),
      _283: (x0,x1) => x0.hasAttribute(x1),
      _284: (x0,x1,x2) => x0.prompt(x1,x2),
      _285: (x0,x1) => x0.querySelector(x1),
      _286: (x0,x1) => x0.item(x1),
      _287: (x0,x1) => ({method: x0,headers: x1}),
      _288: (x0,x1,x2) => x0.fetch(x1,x2),
      _289: x0 => x0.blob(),
      _290: x0 => globalThis.URL.createObjectURL(x0),
      _291: x0 => x0.click(),
      _292: x0 => globalThis.URL.revokeObjectURL(x0),
      _293: (x0,x1) => x0.confirm(x1),
      _311: (x0,x1) => x0.getItem(x1),
      _312: (x0,x1,x2) => x0.setItem(x1,x2),
      _313: (x0,x1,x2,x3,x4,x5) => x0.arc(x1,x2,x3,x4,x5),
      _314: (x0,x1,x2,x3,x4) => x0.strokeRect(x1,x2,x3,x4),
      _315: x0 => x0.stroke(),
      _316: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _317: (x0,x1) => x0.item(x1),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: x0 => x0.reset(),
      _320: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._320(f,arguments.length,x0) }),
      _321: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._321(f,arguments.length,x0) }),
      _322: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._322(f,arguments.length,x0) }),
      _323: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._323(f,arguments.length,x0) }),
      _324: x0 => x0.focus(),
      _325: (x0,x1) => x0.contains(x1),
      _326: (x0,x1) => x0.prompt(x1),
      _327: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._327(f,arguments.length,x0) }),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._329(f,arguments.length,x0) }),
      _330: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _331: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._331(f,arguments.length,x0) }),
      _332: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._332(f,arguments.length,x0) }),
      _333: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._333(f,arguments.length,x0) }),
      _334: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._334(f,arguments.length,x0) }),
      _335: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._335(f,arguments.length,x0) }),
      _336: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._336(f,arguments.length,x0) }),
      _337: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._337(f,arguments.length,x0) }),
      _338: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._338(f,arguments.length,x0) }),
      _339: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._339(f,arguments.length,x0) }),
      _340: x0 => new BroadcastChannel(x0),
      _341: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._341(f,arguments.length,x0) }),
      _342: (x0,x1) => x0.removeChild(x1),
      _343: (x0,x1) => x0.postMessage(x1),
      _345: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _346: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._346(f,arguments.length,x0) }),
      _347: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._347(f,arguments.length,x0) }),
      _348: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._348(f,arguments.length,x0) }),
      _349: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._349(f,arguments.length,x0) }),
      _350: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._350(f,arguments.length,x0) }),
      _351: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._351(f,arguments.length,x0) }),
      _352: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._352(f,arguments.length,x0) }),
      _353: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._353(f,arguments.length,x0) }),
      _354: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._354(f,arguments.length,x0) }),
      _355: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._355(f,arguments.length,x0) }),
      _356: (x0,x1) => x0.alert(x1),
      _357: (x0,x1,x2) => x0.setProperty(x1,x2),
      _358: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._358(f,arguments.length,x0) }),
      _359: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._359(f,arguments.length,x0) }),
      _360: (x0,x1) => x0.requestAnimationFrame(x1),
      _361: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._361(f,arguments.length,x0) }),
      _362: (x0,x1) => x0.cancelAnimationFrame(x1),
      _363: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._363(f,arguments.length,x0) }),
      _364: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._364(f,arguments.length,x0) }),
      _365: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._365(f,arguments.length,x0) }),
      _366: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._366(f,arguments.length,x0) }),
      _367: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._367(f,arguments.length,x0) }),
      _368: (x0,x1) => x0.removeAttribute(x1),
      _369: (x0,x1) => x0.toggle(x1),
      _370: x0 => x0.save(),
      _371: x0 => x0.clip(),
      _372: x0 => x0.restore(),
      _373: (x0,x1) => x0.remove(x1),
      _374: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _375: (x0,x1,x2,x3,x4,x5) => x0.roundRect(x1,x2,x3,x4,x5),
      _376: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._376(f,arguments.length,x0) }),
      _377: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._377(f,arguments.length,x0) }),
      _378: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._378(f,arguments.length,x0) }),
      _379: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._379(f,arguments.length,x0) }),
      _380: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._380(f,arguments.length,x0) }),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: (x0,x1) => x0.removeItem(x1),
      _383: x0 => x0.reload(),
      _384: x0 => x0.print(),
      _385: (x0,x1) => x0.querySelectorAll(x1),
      _386: () => new XMLHttpRequest(),
      _389: (x0,x1,x2) => x0.setRequestHeader(x1,x2),
      _390: (x0,x1) => x0.send(x1),
      _391: x0 => x0.send(),
      _393: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._393(f,arguments.length,x0) }),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      _396: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      _398: x0 => x0.stopPropagation(),
      _401: (x0,x1) => new WebSocket(x0,x1),
      _402: (x0,x1) => x0.send(x1),
      _403: (x0,x1,x2) => x0.close(x1,x2),
      _405: x0 => x0.close(),
      _406: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._406(f,arguments.length,x0) }),
      _407: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._407(f,arguments.length,x0) }),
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
      _419: x0 => x0.disconnect(),
      _420: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._420(f,arguments.length,x0,x1) }),
      _421: x0 => new MutationObserver(x0),
      _422: () => ({}),
      _423: (x0,x1,x2) => x0.observe(x1,x2),
      _424: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._424(f,arguments.length,x0) }),
      _425: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._425(f,arguments.length,x0) }),
      _426: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._426(f,arguments.length,x0) }),
      _427: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._427(f,arguments.length,x0) }),
      _428: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._428(f,arguments.length,x0) }),
      _429: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._429(f,arguments.length,x0) }),
      _430: (x0,x1) => x0.contains(x1),
      _431: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._431(f,arguments.length,x0) }),
      _432: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._432(f,arguments.length,x0) }),
      _433: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._433(f,arguments.length,x0) }),
      _434: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._434(f,arguments.length,x0) }),
      _435: x0 => x0.getBoundingClientRect(),
      _436: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._436(f,arguments.length,x0) }),
      _437: (x0,x1) => x0.setPointerCapture(x1),
      _438: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._438(f,arguments.length,x0) }),
      _439: (x0,x1) => x0.hasPointerCapture(x1),
      _440: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._440(f,arguments.length,x0) }),
      _441: (x0,x1) => x0.setLineDash(x1),
      _442: (x0,x1,x2) => x0.translate(x1,x2),
      _443: (x0,x1) => x0.rotate(x1),
      _444: (x0,x1,x2,x3,x4,x5,x6) => x0.bezierCurveTo(x1,x2,x3,x4,x5,x6),
      _445: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._445(f,arguments.length,x0) }),
      _446: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._446(f,arguments.length,x0) }),
      _447: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._447(f,arguments.length,x0) }),
      _448: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._448(f,arguments.length,x0) }),
      _449: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._449(f,arguments.length,x0) }),
      _450: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._450(f,arguments.length,x0) }),
      _451: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._451(f,arguments.length,x0) }),
      _452: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _453: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._453(f,arguments.length,x0) }),
      _454: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._454(f,arguments.length,x0) }),
      _455: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._455(f,arguments.length,x0) }),
      _456: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._456(f,arguments.length,x0) }),
      _457: (module,f) => finalizeWrapper(f, function() { return module.exports._457(f,arguments.length) }),
      _458: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _459: (module,f) => finalizeWrapper(f, function() { return module.exports._459(f,arguments.length) }),
      _460: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._460(f,arguments.length,x0) }),
      _461: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._461(f,arguments.length,x0) }),
      _462: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._462(f,arguments.length,x0) }),
      _463: x0 => x0.hasChildNodes(),
      _464: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._464(f,arguments.length,x0) }),
      _465: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._465(f,arguments.length,x0) }),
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
      _492: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._492(f,arguments.length,x0) }),
      _493: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._493(f,arguments.length,x0) }),
      _494: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._494(f,arguments.length,x0) }),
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
      _505: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._505(f,arguments.length,x0) }),
      _506: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._506(f,arguments.length,x0) }),
      _507: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _508: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._508(f,arguments.length,x0) }),
      _509: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._509(f,arguments.length,x0) }),
      _510: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._510(f,arguments.length,x0) }),
      _511: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._511(f,arguments.length,x0) }),
      _512: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._512(f,arguments.length,x0) }),
      _513: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._513(f,arguments.length,x0) }),
      _514: (x0,x1,x2) => x0.scale(x1,x2),
      _515: (x0,x1) => x0.getComputedStyle(x1),
      _516: (x0,x1) => x0.getPropertyValue(x1),
      _517: x0 => x0.play(),
      _518: x0 => x0.pause(),
      _519: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._519(f,arguments.length,x0) }),
      _520: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._520(f,arguments.length,x0) }),
      _521: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._521(f,arguments.length,x0) }),
      _522: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._522(f,arguments.length,x0) }),
      _523: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._523(f,arguments.length,x0) }),
      _524: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._524(f,arguments.length,x0) }),
      _525: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._525(f,arguments.length,x0) }),
      _526: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._526(f,arguments.length,x0) }),
      _527: (x0,x1) => x0.namedItem(x1),
      _528: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._528(f,arguments.length,x0) }),
      _529: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _530: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._530(f,arguments.length,x0) }),
      _531: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._531(f,arguments.length,x0) }),
      _532: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._532(f,arguments.length,x0) }),
      _533: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._533(f,arguments.length,x0) }),
      _534: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._534(f,arguments.length,x0) }),
      _535: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._535(f,arguments.length,x0) }),
      _536: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._536(f,arguments.length,x0) }),
      _537: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._537(f,arguments.length,x0) }),
      _538: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._538(f,arguments.length,x0) }),
      _539: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._539(f,arguments.length,x0) }),
      _540: (x0,x1) => x0.removeProperty(x1),
      _541: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._541(f,arguments.length,x0) }),
      _542: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._542(f,arguments.length,x0) }),
      _543: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._543(f,arguments.length,x0) }),
      _544: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._544(f,arguments.length,x0) }),
      _545: x0 => x0.scrollIntoView(),
      _546: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._546(f,arguments.length,x0) }),
      _547: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._547(f,arguments.length,x0) }),
      _548: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._548(f,arguments.length,x0) }),
      _549: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._549(f,arguments.length,x0) }),
      _550: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._550(f,arguments.length,x0) }),
      _551: x0 => ({once: x0}),
      _552: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._552(f,arguments.length,x0) }),
      _553: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._553(f,arguments.length,x0) }),
      _554: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._554(f,arguments.length,x0) }),
      _555: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._555(f,arguments.length,x0) }),
      _556: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._556(f,arguments.length,x0) }),
      _557: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._557(f,arguments.length,x0) }),
      _558: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._558(f,arguments.length,x0) }),
      _559: x0 => new CustomEvent(x0),
      _560: (x0,x1) => x0.dispatchEvent(x1),
      _561: (x0,x1,x2) => x0.open(x1,x2),
      _562: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._562(f,arguments.length,x0) }),
      _563: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._563(f,arguments.length,x0) }),
      _564: () => new FormData(),
      _565: (x0,x1,x2) => x0.append(x1,x2),
      _566: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._566(f,arguments.length,x0) }),
      _567: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._567(f,arguments.length,x0) }),
      _571: o => o instanceof Array,
      _581: a => a.length,
      _583: (a, i) => a[i],
      _586: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _589: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _590: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _591: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _592: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _593: o => o instanceof Uint8ClampedArray,
      _594: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _595: o => o instanceof Uint16Array,
      _596: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _597: o => o instanceof Int16Array,
      _598: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _599: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _600: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _601: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _602: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _605: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _606: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _607: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _608: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _609: (a, i) => a.push(i),
      _610: (t, s) => t.set(s),
      _612: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _614: o => o.buffer,
      _615: o => o.byteOffset,
      _616: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _617: (b, o) => new DataView(b, o),
      _618: (b, o, l) => new DataView(b, o, l),
      _619: Function.prototype.call.bind(DataView.prototype.getUint8),
      _620: Function.prototype.call.bind(DataView.prototype.setUint8),
      _621: Function.prototype.call.bind(DataView.prototype.getInt8),
      _622: Function.prototype.call.bind(DataView.prototype.setInt8),
      _623: Function.prototype.call.bind(DataView.prototype.getUint16),
      _624: Function.prototype.call.bind(DataView.prototype.setUint16),
      _625: Function.prototype.call.bind(DataView.prototype.getInt16),
      _626: Function.prototype.call.bind(DataView.prototype.setInt16),
      _627: Function.prototype.call.bind(DataView.prototype.getUint32),
      _628: Function.prototype.call.bind(DataView.prototype.setUint32),
      _629: Function.prototype.call.bind(DataView.prototype.getInt32),
      _630: Function.prototype.call.bind(DataView.prototype.setInt32),
      _635: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _636: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _637: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _638: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _639: Function.prototype.call.bind(Number.prototype.toString),
      _640: Function.prototype.call.bind(BigInt.prototype.toString),
      _641: Function.prototype.call.bind(Number.prototype.toString),
      _642: (d, digits) => d.toFixed(digits),
      _645: (d, precision) => d.toPrecision(precision),
      _680: (x0,x1) => { x0.onerror = x1 },
      _682: (x0,x1) => { x0.onload = x1 },
      _699: x0 => x0.status,
      _704: x0 => x0.responseText,
      _747: (x0,x1) => { x0.title = x1 },
      _768: (x0,x1) => { x0.innerText = x1 },
      _776: x0 => x0.offsetWidth,
      _777: x0 => x0.offsetHeight,
      _778: x0 => x0.style,
      _919: (x0,x1) => { x0.onwheel = x1 },
      _941: (x0,x1) => { x0.onpointerdown = x1 },
      _943: (x0,x1) => { x0.onpointermove = x1 },
      _975: x0 => x0.dataset,
      _981: (x0,x1) => { x0.tabIndex = x1 },
      _983: (x0,x1,x2) => { x0[x1] = x2 },
      _1031: x0 => x0.content,
      _1135: (x0,x1) => { x0.target = x1 },
      _1137: (x0,x1) => { x0.download = x1 },
      _1141: (x0,x1) => { x0.rel = x1 },
      _1162: (x0,x1) => { x0.href = x1 },
      _1208: (x0,x1) => { x0.alt = x1 },
      _1210: (x0,x1) => { x0.src = x1 },
      _1234: (x0,x1) => { x0.loading = x1 },
      _1255: (x0,x1) => { x0.src = x1 },
      _1262: (x0,x1) => { x0.allow = x1 },
      _1384: (x0,x1) => { x0.src = x1 },
      _1392: (x0,x1) => { x0.preload = x1 },
      _1396: x0 => x0.currentTime,
      _1397: (x0,x1) => { x0.currentTime = x1 },
      _1398: x0 => x0.duration,
      _1399: x0 => x0.paused,
      _1414: (x0,x1) => { x0.controls = x1 },
      _1688: x0 => x0.elements,
      _1692: (x0,x1) => { x0.htmlFor = x1 },
      _1708: (x0,x1) => { x0.autocomplete = x1 },
      _1711: x0 => x0.checked,
      _1712: (x0,x1) => { x0.checked = x1 },
      _1716: (x0,x1) => { x0.disabled = x1 },
      _1718: x0 => x0.files,
      _1736: (x0,x1) => { x0.max = x1 },
      _1738: (x0,x1) => { x0.maxLength = x1 },
      _1740: (x0,x1) => { x0.min = x1 },
      _1745: x0 => x0.name,
      _1746: (x0,x1) => { x0.name = x1 },
      _1750: (x0,x1) => { x0.placeholder = x1 },
      _1754: (x0,x1) => { x0.required = x1 },
      _1760: (x0,x1) => { x0.step = x1 },
      _1761: x0 => x0.type,
      _1762: (x0,x1) => { x0.type = x1 },
      _1765: x0 => x0.value,
      _1766: (x0,x1) => { x0.value = x1 },
      _1777: x0 => x0.selectionStart,
      _1800: (x0,x1) => { x0.disabled = x1 },
      _1815: (x0,x1) => { x0.type = x1 },
      _1855: x0 => x0.value,
      _1856: (x0,x1) => { x0.value = x1 },
      _1874: (x0,x1) => { x0.selected = x1 },
      _1876: (x0,x1) => { x0.value = x1 },
      _1878: (x0,x1) => { x0.text = x1 },
      _1896: (x0,x1) => { x0.maxLength = x1 },
      _1899: x0 => x0.name,
      _1900: (x0,x1) => { x0.name = x1 },
      _1902: (x0,x1) => { x0.placeholder = x1 },
      _1906: (x0,x1) => { x0.required = x1 },
      _1908: (x0,x1) => { x0.rows = x1 },
      _1914: x0 => x0.value,
      _1915: (x0,x1) => { x0.value = x1 },
      _2001: x0 => x0.open,
      _2037: x0 => x0.content,
      _2057: x0 => x0.width,
      _2058: (x0,x1) => { x0.width = x1 },
      _2059: x0 => x0.height,
      _2060: (x0,x1) => { x0.height = x1 },
      _2106: (x0,x1) => { x0.strokeStyle = x1 },
      _2108: (x0,x1) => { x0.fillStyle = x1 },
      _2120: (x0,x1) => { x0.lineWidth = x1 },
      _2122: (x0,x1) => { x0.lineCap = x1 },
      _2130: (x0,x1) => { x0.font = x1 },
      _2132: (x0,x1) => { x0.textAlign = x1 },
      _2134: (x0,x1) => { x0.textBaseline = x1 },
      _2459: () => globalThis.window,
      _2493: x0 => x0.document,
      _2496: x0 => x0.location,
      _2497: x0 => x0.history,
      _2524: x0 => x0.scrollY,
      _2531: x0 => x0.devicePixelRatio,
      _2774: x0 => x0.performance,
      _2779: x0 => x0.localStorage,
      _2786: x0 => x0.href,
      _2787: (x0,x1) => { x0.href = x1 },
      _2793: x0 => x0.hostname,
      _2797: x0 => x0.pathname,
      _2801: x0 => x0.hash,
      _2953: x0 => x0.data,
      _3000: (x0,x1) => { x0.onmessage = x1 },
      _3325: x0 => x0.readyState,
      _3334: x0 => x0.protocol,
      _3338: (x0,x1) => { x0.binaryType = x1 },
      _3341: x0 => x0.code,
      _3342: x0 => x0.reason,
      _5009: x0 => x0.type,
      _5010: x0 => x0.target,
      _5059: x0 => x0.length,
      _5061: x0 => x0.length,
      _5065: (x0,x1) => { x0.childList = x1 },
      _5071: (x0,x1) => { x0.subtree = x1 },
      _5096: x0 => x0.nodeType,
      _5099: x0 => x0.isConnected,
      _5101: x0 => x0.parentNode,
      _5102: x0 => x0.parentElement,
      _5103: x0 => x0.childNodes,
      _5104: x0 => x0.firstChild,
      _5111: (x0,x1) => { x0.textContent = x1 },
      _5115: () => globalThis.document,
      _5172: x0 => x0.documentElement,
      _5174: x0 => x0.scrollingElement,
      _5184: x0 => x0.referrer,
      _5188: x0 => x0.readyState,
      _5190: (x0,x1) => { x0.title = x1 },
      _5193: x0 => x0.body,
      _5195: x0 => x0.head,
      _5206: x0 => x0.hidden,
      _5236: x0 => x0.activeElement,
      _5517: x0 => x0.tagName,
      _5519: (x0,x1) => { x0.id = x1 },
      _5521: (x0,x1) => { x0.className = x1 },
      _5522: x0 => x0.classList,
      _5528: x0 => x0.scrollTop,
      _5529: (x0,x1) => { x0.scrollTop = x1 },
      _5533: x0 => x0.scrollHeight,
      _5536: x0 => x0.clientWidth,
      _5537: x0 => x0.clientHeight,
      _5542: x0 => x0.innerHTML,
      _5543: (x0,x1) => { x0.innerHTML = x1 },
      _5546: x0 => x0.children,
      _5548: x0 => x0.lastElementChild,
      _5550: x0 => x0.previousElementSibling,
      _5848: x0 => x0.clientX,
      _5849: x0 => x0.clientY,
      _5915: x0 => x0.deltaY,
      _5947: x0 => x0.key,
      _5948: x0 => x0.code,
      _6083: x0 => x0.pointerId,
      _7060: x0 => x0.length,
      _7568: x0 => x0.ok,
      _9586: (x0,x1) => { x0.cssText = x1 },
      _9594: (x0,x1) => { x0.alignItems = x1 },
      _9640: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9642: (x0,x1) => { x0.background = x1 },
      _9650: (x0,x1) => { x0.backgroundColor = x1 },
      _9652: (x0,x1) => { x0.backgroundImage = x1 },
      _9656: (x0,x1) => { x0.backgroundPosition = x1 },
      _9668: (x0,x1) => { x0.backgroundSize = x1 },
      _9696: (x0,x1) => { x0.border = x1 },
      _9726: (x0,x1) => { x0.borderBottom = x1 },
      _9812: (x0,x1) => { x0.borderRadius = x1 },
      _9848: (x0,x1) => { x0.bottom = x1 },
      _9852: (x0,x1) => { x0.boxShadow = x1 },
      _9864: (x0,x1) => { x0.boxSizing = x1 },
      _9892: (x0,x1) => { x0.color = x1 },
      _9964: (x0,x1) => { x0.cursor = x1 },
      _9973: x0 => x0.display,
      _9974: (x0,x1) => { x0.display = x1 },
      _10006: (x0,x1) => { x0.flex = x1 },
      _10010: (x0,x1) => { x0.flexDirection = x1 },
      _10014: (x0,x1) => { x0.flexGrow = x1 },
      _10018: (x0,x1) => { x0.flexWrap = x1 },
      _10038: (x0,x1) => { x0.fontFamily = x1 },
      _10050: (x0,x1) => { x0.fontSize = x1 },
      _10086: (x0,x1) => { x0.fontWeight = x1 },
      _10096: (x0,x1) => { x0.gap = x1 },
      _10132: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10137: x0 => x0.height,
      _10138: (x0,x1) => { x0.height = x1 },
      _10170: (x0,x1) => { x0.inset = x1 },
      _10188: (x0,x1) => { x0.justifyContent = x1 },
      _10194: (x0,x1) => { x0.left = x1 },
      _10196: (x0,x1) => { x0.letterSpacing = x1 },
      _10206: (x0,x1) => { x0.lineHeight = x1 },
      _10216: (x0,x1) => { x0.listStyle = x1 },
      _10224: (x0,x1) => { x0.margin = x1 },
      _10232: (x0,x1) => { x0.marginBottom = x1 },
      _10242: (x0,x1) => { x0.marginLeft = x1 },
      _10244: (x0,x1) => { x0.marginRight = x1 },
      _10246: (x0,x1) => { x0.marginTop = x1 },
      _10310: (x0,x1) => { x0.maxWidth = x1 },
      _10314: (x0,x1) => { x0.minHeight = x1 },
      _10320: (x0,x1) => { x0.minWidth = x1 },
      _10332: (x0,x1) => { x0.objectFit = x1 },
      _10350: (x0,x1) => { x0.opacity = x1 },
      _10366: (x0,x1) => { x0.overflow = x1 },
      _10400: (x0,x1) => { x0.overflowY = x1 },
      _10414: (x0,x1) => { x0.padding = x1 },
      _10422: (x0,x1) => { x0.paddingBottom = x1 },
      _10434: (x0,x1) => { x0.paddingTop = x1 },
      _10452: (x0,x1) => { x0.perspective = x1 },
      _10454: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10462: (x0,x1) => { x0.pointerEvents = x1 },
      _10464: (x0,x1) => { x0.position = x1 },
      _10494: (x0,x1) => { x0.right = x1 },
      _10674: (x0,x1) => { x0.textAlign = x1 },
      _10690: (x0,x1) => { x0.textDecoration = x1 },
      _10756: (x0,x1) => { x0.top = x1 },
      _10760: (x0,x1) => { x0.transform = x1 },
      _10764: (x0,x1) => { x0.transformOrigin = x1 },
      _10766: (x0,x1) => { x0.transformStyle = x1 },
      _10768: (x0,x1) => { x0.transition = x1 },
      _10784: (x0,x1) => { x0.userSelect = x1 },
      _10820: (x0,x1) => { x0.whiteSpace = x1 },
      _10828: (x0,x1) => { x0.width = x1 },
      _10856: (x0,x1) => { x0.zIndex = x1 },
      _11196: x0 => x0.name,
      _11531: x0 => x0.top,
      _11534: x0 => x0.left,
      _11541: x0 => x0.width,
      _11543: x0 => x0.height,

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
