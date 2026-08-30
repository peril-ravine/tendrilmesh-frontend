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
      _270: (x0,x1) => x0.append(x1),
      _271: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._271(f,arguments.length,x0) }),
      _272: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _273: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._273(f,arguments.length,x0) }),
      _274: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._274(f,arguments.length,x0) }),
      _275: (x0,x1) => x0.contains(x1),
      _276: (x0,x1) => x0.contains(x1),
      _277: (x0,x1) => x0.removeChild(x1),
      _278: (x0,x1) => x0.appendChild(x1),
      _279: x0 => new BroadcastChannel(x0),
      _280: (x0,x1) => x0.postMessage(x1),
      _281: x0 => x0.close(),
      _282: (x0,x1) => x0.getAttribute(x1),
      _283: (x0,x1) => x0.getElementById(x1),
      _284: (x0,x1,x2) => x0.setProperty(x1,x2),
      _285: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._285(f,arguments.length,x0) }),
      _286: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._286(f,arguments.length,x0) }),
      _287: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._287(f,arguments.length,x0) }),
      _288: (x0,x1) => x0.remove(x1),
      _289: (x0,x1) => x0.add(x1),
      _290: x0 => x0.click(),
      _291: x0 => x0.remove(),
      _292: (x0,x1) => x0.querySelectorAll(x1),
      _293: (x0,x1) => x0.item(x1),
      _294: (x0,x1,x2) => x0.setData(x1,x2),
      _295: (x0,x1) => x0.getData(x1),
      _296: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._296(f,arguments.length,x0) }),
      _297: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._297(f,arguments.length,x0) }),
      _298: (x0,x1) => x0.item(x1),
      _299: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _300: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._300(f,arguments.length,x0) }),
      _301: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._301(f,arguments.length,x0) }),
      _302: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._302(f,arguments.length,x0) }),
      _303: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._303(f,arguments.length,x0) }),
      _304: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._304(f,arguments.length,x0) }),
      _305: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._305(f,arguments.length,x0) }),
      _306: (x0,x1) => x0.confirm(x1),
      _307: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._307(f,arguments.length,x0) }),
      _308: (x0,x1) => x0.prompt(x1),
      _309: (x0,x1,x2) => x0.prompt(x1,x2),
      _310: x0 => x0.reload(),
      _311: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._311(f,arguments.length,x0) }),
      _312: x0 => new MessageEvent(x0),
      _313: (x0,x1) => x0.dispatchEvent(x1),
      _314: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._314(f,arguments.length,x0) }),
      _315: (x0,x1) => x0.getContext(x1),
      _316: x0 => x0.save(),
      _317: x0 => x0.beginPath(),
      _318: (x0,x1,x2) => x0.moveTo(x1,x2),
      _319: (x0,x1,x2) => x0.lineTo(x1,x2),
      _320: x0 => x0.stroke(),
      _321: x0 => x0.restore(),
      _322: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _323: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._323(f,arguments.length,x0) }),
      _324: (x0,x1) => x0.requestAnimationFrame(x1),
      _325: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _326: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _327: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._327(f,arguments.length,x0) }),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: (x0,x1,x2) => x0.translate(x1,x2),
      _330: (x0,x1) => x0.rotate(x1),
      _331: x0 => x0.fill(),
      _333: (module,f) => finalizeWrapper(f, function() { return module.exports._333(f,arguments.length) }),
      _334: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _335: (module,f) => finalizeWrapper(f, function() { return module.exports._335(f,arguments.length) }),
      _336: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _337: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._337(f,arguments.length,x0) }),
      _338: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._338(f,arguments.length,x0) }),
      _339: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._339(f,arguments.length,x0) }),
      _340: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._340(f,arguments.length,x0) }),
      _341: (x0,x1) => x0.toggle(x1),
      _342: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._342(f,arguments.length,x0) }),
      _343: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._343(f,arguments.length,x0) }),
      _344: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._344(f,arguments.length,x0) }),
      _345: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._345(f,arguments.length,x0) }),
      _346: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._346(f,arguments.length,x0) }),
      _347: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._347(f,arguments.length,x0) }),
      _348: x0 => x0.getBoundingClientRect(),
      _349: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._349(f,arguments.length,x0) }),
      _350: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._350(f,arguments.length,x0) }),
      _351: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._351(f,arguments.length,x0) }),
      _352: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._352(f,arguments.length,x0) }),
      _353: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._353(f,arguments.length,x0) }),
      _354: (x0,x1,x2) => x0.setItem(x1,x2),
      _355: (x0,x1) => x0.getItem(x1),
      _356: (x0,x1) => x0.removeItem(x1),
      _357: (x0,x1,x2) => x0.open(x1,x2),
      _358: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._358(f,arguments.length,x0) }),
      _359: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._359(f,arguments.length,x0) }),
      _360: () => new FormData(),
      _361: (x0,x1,x2) => x0.append(x1,x2),
      _362: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._362(f,arguments.length,x0) }),
      _363: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._363(f,arguments.length,x0) }),
      _366: o => o instanceof Array,
      _369: (a, l) => a.length = l,
      _376: a => a.length,
      _378: (a, i) => a[i],
      _379: (a, i, v) => a[i] = v,
      _381: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _384: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _385: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _386: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _387: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _388: o => o instanceof Uint8ClampedArray,
      _389: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _390: o => o instanceof Uint16Array,
      _391: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _392: o => o instanceof Int16Array,
      _393: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _394: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _395: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _396: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _397: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _400: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _401: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _402: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _403: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _404: (a, i) => a.push(i),
      _405: (t, s) => t.set(s),
      _407: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _409: o => o.buffer,
      _410: o => o.byteOffset,
      _411: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _412: (b, o) => new DataView(b, o),
      _413: (b, o, l) => new DataView(b, o, l),
      _414: Function.prototype.call.bind(DataView.prototype.getUint8),
      _415: Function.prototype.call.bind(DataView.prototype.setUint8),
      _416: Function.prototype.call.bind(DataView.prototype.getInt8),
      _417: Function.prototype.call.bind(DataView.prototype.setInt8),
      _418: Function.prototype.call.bind(DataView.prototype.getUint16),
      _419: Function.prototype.call.bind(DataView.prototype.setUint16),
      _420: Function.prototype.call.bind(DataView.prototype.getInt16),
      _421: Function.prototype.call.bind(DataView.prototype.setInt16),
      _422: Function.prototype.call.bind(DataView.prototype.getUint32),
      _423: Function.prototype.call.bind(DataView.prototype.setUint32),
      _424: Function.prototype.call.bind(DataView.prototype.getInt32),
      _425: Function.prototype.call.bind(DataView.prototype.setInt32),
      _430: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _431: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _432: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _433: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _434: Function.prototype.call.bind(Number.prototype.toString),
      _435: Function.prototype.call.bind(BigInt.prototype.toString),
      _436: Function.prototype.call.bind(Number.prototype.toString),
      _475: (x0,x1) => { x0.onerror = x1 },
      _477: (x0,x1) => { x0.onload = x1 },
      _494: x0 => x0.status,
      _499: x0 => x0.responseText,
      _543: (x0,x1) => { x0.title = x1 },
      _558: (x0,x1) => { x0.draggable = x1 },
      _564: (x0,x1) => { x0.innerText = x1 },
      _572: x0 => x0.offsetWidth,
      _573: x0 => x0.offsetHeight,
      _574: x0 => x0.style,
      _827: x0 => x0.content,
      _931: (x0,x1) => { x0.target = x1 },
      _958: (x0,x1) => { x0.href = x1 },
      _1004: (x0,x1) => { x0.alt = x1 },
      _1006: (x0,x1) => { x0.src = x1 },
      _1051: (x0,x1) => { x0.src = x1 },
      _1058: (x0,x1) => { x0.allow = x1 },
      _1182: (x0,x1) => { x0.src = x1 },
      _1212: (x0,x1) => { x0.controls = x1 },
      _1491: (x0,x1) => { x0.htmlFor = x1 },
      _1503: (x0,x1) => { x0.accept = x1 },
      _1517: x0 => x0.files,
      _1545: (x0,x1) => { x0.name = x1 },
      _1549: (x0,x1) => { x0.placeholder = x1 },
      _1553: (x0,x1) => { x0.required = x1 },
      _1561: (x0,x1) => { x0.type = x1 },
      _1564: x0 => x0.value,
      _1565: (x0,x1) => { x0.value = x1 },
      _1614: (x0,x1) => { x0.type = x1 },
      _1654: x0 => x0.value,
      _1655: (x0,x1) => { x0.value = x1 },
      _1673: (x0,x1) => { x0.selected = x1 },
      _1675: (x0,x1) => { x0.value = x1 },
      _1677: (x0,x1) => { x0.text = x1 },
      _1695: (x0,x1) => { x0.maxLength = x1 },
      _1714: (x0,x1) => { x0.value = x1 },
      _1856: x0 => x0.width,
      _1857: (x0,x1) => { x0.width = x1 },
      _1858: x0 => x0.height,
      _1859: (x0,x1) => { x0.height = x1 },
      _1914: (x0,x1) => { x0.strokeStyle = x1 },
      _1916: (x0,x1) => { x0.fillStyle = x1 },
      _1928: (x0,x1) => { x0.lineWidth = x1 },
      _1930: (x0,x1) => { x0.lineCap = x1 },
      _2247: (x0,x1) => { x0.dropEffect = x1 },
      _2249: (x0,x1) => { x0.effectAllowed = x1 },
      _2264: x0 => x0.dataTransfer,
      _2268: () => globalThis.window,
      _2308: x0 => x0.location,
      _2591: x0 => x0.localStorage,
      _2599: (x0,x1) => { x0.href = x1 },
      _2605: x0 => x0.hostname,
      _2609: x0 => x0.pathname,
      _2766: x0 => x0.data,
      _2813: (x0,x1) => { x0.onmessage = x1 },
      _3138: x0 => x0.readyState,
      _3147: x0 => x0.protocol,
      _3151: (x0,x1) => { x0.binaryType = x1 },
      _3154: x0 => x0.code,
      _3155: x0 => x0.reason,
      _4823: x0 => x0.target,
      _4872: x0 => x0.length,
      _4875: x0 => x0.length,
      _4919: x0 => x0.parentNode,
      _4922: x0 => x0.firstChild,
      _4929: (x0,x1) => { x0.textContent = x1 },
      _4933: () => globalThis.document,
      _4993: x0 => x0.documentElement,
      _5011: (x0,x1) => { x0.title = x1 },
      _5014: x0 => x0.body,
      _5346: (x0,x1) => { x0.id = x1 },
      _5348: (x0,x1) => { x0.className = x1 },
      _5349: x0 => x0.classList,
      _5356: (x0,x1) => { x0.scrollTop = x1 },
      _5360: x0 => x0.scrollHeight,
      _5370: (x0,x1) => { x0.innerHTML = x1 },
      _5373: x0 => x0.children,
      _6888: x0 => x0.length,
      _9426: (x0,x1) => { x0.alignItems = x1 },
      _9472: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9474: (x0,x1) => { x0.background = x1 },
      _9482: (x0,x1) => { x0.backgroundColor = x1 },
      _9484: (x0,x1) => { x0.backgroundImage = x1 },
      _9488: (x0,x1) => { x0.backgroundPosition = x1 },
      _9500: (x0,x1) => { x0.backgroundSize = x1 },
      _9528: (x0,x1) => { x0.border = x1 },
      _9558: (x0,x1) => { x0.borderBottom = x1 },
      _9632: (x0,x1) => { x0.borderLeft = x1 },
      _9644: (x0,x1) => { x0.borderRadius = x1 },
      _9646: (x0,x1) => { x0.borderRight = x1 },
      _9664: (x0,x1) => { x0.borderTop = x1 },
      _9680: (x0,x1) => { x0.bottom = x1 },
      _9684: (x0,x1) => { x0.boxShadow = x1 },
      _9696: (x0,x1) => { x0.boxSizing = x1 },
      _9724: (x0,x1) => { x0.color = x1 },
      _9796: (x0,x1) => { x0.cursor = x1 },
      _9806: (x0,x1) => { x0.display = x1 },
      _9838: (x0,x1) => { x0.flex = x1 },
      _9842: (x0,x1) => { x0.flexDirection = x1 },
      _9846: (x0,x1) => { x0.flexGrow = x1 },
      _9850: (x0,x1) => { x0.flexWrap = x1 },
      _9870: (x0,x1) => { x0.fontFamily = x1 },
      _9882: (x0,x1) => { x0.fontSize = x1 },
      _9918: (x0,x1) => { x0.fontWeight = x1 },
      _9928: (x0,x1) => { x0.gap = x1 },
      _9964: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _9970: (x0,x1) => { x0.height = x1 },
      _10020: (x0,x1) => { x0.justifyContent = x1 },
      _10026: (x0,x1) => { x0.left = x1 },
      _10028: (x0,x1) => { x0.letterSpacing = x1 },
      _10038: (x0,x1) => { x0.lineHeight = x1 },
      _10048: (x0,x1) => { x0.listStyle = x1 },
      _10054: (x0,x1) => { x0.listStyleType = x1 },
      _10056: (x0,x1) => { x0.margin = x1 },
      _10064: (x0,x1) => { x0.marginBottom = x1 },
      _10074: (x0,x1) => { x0.marginLeft = x1 },
      _10076: (x0,x1) => { x0.marginRight = x1 },
      _10078: (x0,x1) => { x0.marginTop = x1 },
      _10136: (x0,x1) => { x0.maxHeight = x1 },
      _10142: (x0,x1) => { x0.maxWidth = x1 },
      _10146: (x0,x1) => { x0.minHeight = x1 },
      _10152: (x0,x1) => { x0.minWidth = x1 },
      _10164: (x0,x1) => { x0.objectFit = x1 },
      _10198: (x0,x1) => { x0.overflow = x1 },
      _10232: (x0,x1) => { x0.overflowY = x1 },
      _10246: (x0,x1) => { x0.padding = x1 },
      _10254: (x0,x1) => { x0.paddingBottom = x1 },
      _10266: (x0,x1) => { x0.paddingTop = x1 },
      _10284: (x0,x1) => { x0.perspective = x1 },
      _10286: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10294: (x0,x1) => { x0.pointerEvents = x1 },
      _10296: (x0,x1) => { x0.position = x1 },
      _10326: (x0,x1) => { x0.right = x1 },
      _10506: (x0,x1) => { x0.textAlign = x1 },
      _10522: (x0,x1) => { x0.textDecoration = x1 },
      _10588: (x0,x1) => { x0.top = x1 },
      _10592: (x0,x1) => { x0.transform = x1 },
      _10596: (x0,x1) => { x0.transformOrigin = x1 },
      _10598: (x0,x1) => { x0.transformStyle = x1 },
      _10600: (x0,x1) => { x0.transition = x1 },
      _10616: (x0,x1) => { x0.userSelect = x1 },
      _10652: (x0,x1) => { x0.whiteSpace = x1 },
      _10660: (x0,x1) => { x0.width = x1 },
      _10688: (x0,x1) => { x0.zIndex = x1 },
      _11375: x0 => x0.width,
      _11377: x0 => x0.height,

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
