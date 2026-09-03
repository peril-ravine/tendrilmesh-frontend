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
      _271: (x0,x1) => x0.getElementById(x1),
      _272: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._272(f,arguments.length,x0) }),
      _273: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _274: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._274(f,arguments.length,x0) }),
      _275: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._275(f,arguments.length,x0) }),
      _276: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._276(f,arguments.length,x0) }),
      _277: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._277(f,arguments.length,x0) }),
      _278: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._278(f,arguments.length,x0) }),
      _279: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._279(f,arguments.length,x0) }),
      _280: (x0,x1) => x0.alert(x1),
      _281: (x0,x1) => x0.getAttribute(x1),
      _282: (x0,x1) => x0.appendChild(x1),
      _283: (x0,x1,x2) => x0.setProperty(x1,x2),
      _284: x0 => x0.remove(),
      _285: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _286: (x0,x1) => x0.getContext(x1),
      _287: x0 => x0.save(),
      _288: x0 => x0.beginPath(),
      _289: (x0,x1,x2) => x0.moveTo(x1,x2),
      _290: (x0,x1,x2) => x0.lineTo(x1,x2),
      _291: x0 => x0.stroke(),
      _292: x0 => x0.restore(),
      _293: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _294: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._294(f,arguments.length,x0) }),
      _295: (x0,x1) => x0.requestAnimationFrame(x1),
      _296: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _297: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _298: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._298(f,arguments.length,x0) }),
      _299: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._299(f,arguments.length,x0) }),
      _300: (x0,x1,x2) => x0.translate(x1,x2),
      _301: (x0,x1) => x0.rotate(x1),
      _302: x0 => x0.fill(),
      _304: (module,f) => finalizeWrapper(f, function() { return module.exports._304(f,arguments.length) }),
      _305: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _306: (module,f) => finalizeWrapper(f, function() { return module.exports._306(f,arguments.length) }),
      _307: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._307(f,arguments.length,x0) }),
      _308: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._308(f,arguments.length,x0) }),
      _309: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._309(f,arguments.length,x0) }),
      _310: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._310(f,arguments.length,x0) }),
      _311: (x0,x1) => x0.toggle(x1),
      _312: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._312(f,arguments.length,x0) }),
      _313: (x0,x1) => x0.contains(x1),
      _314: (x0,x1) => x0.add(x1),
      _315: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._315(f,arguments.length,x0) }),
      _316: x0 => new BroadcastChannel(x0),
      _317: (x0,x1) => x0.postMessage(x1),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (x0,x1) => x0.remove(x1),
      _321: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._321(f,arguments.length,x0) }),
      _322: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _323: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._323(f,arguments.length,x0) }),
      _324: x0 => x0.getBoundingClientRect(),
      _325: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._325(f,arguments.length,x0) }),
      _326: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._326(f,arguments.length,x0) }),
      _327: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._327(f,arguments.length,x0) }),
      _328: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._328(f,arguments.length,x0) }),
      _329: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._329(f,arguments.length,x0) }),
      _330: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._330(f,arguments.length,x0) }),
      _331: (x0,x1,x2) => x0.setItem(x1,x2),
      _332: (x0,x1) => x0.getItem(x1),
      _333: (x0,x1) => x0.removeItem(x1),
      _334: (x0,x1,x2) => x0.open(x1,x2),
      _335: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._335(f,arguments.length,x0) }),
      _336: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._336(f,arguments.length,x0) }),
      _345: o => o instanceof Array,
      _355: a => a.length,
      _357: (a, i) => a[i],
      _360: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _363: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _364: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _365: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _366: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _367: o => o instanceof Uint8ClampedArray,
      _368: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _369: o => o instanceof Uint16Array,
      _370: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _371: o => o instanceof Int16Array,
      _372: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _373: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _374: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _375: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _376: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _379: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _380: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _381: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _382: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _383: (a, i) => a.push(i),
      _384: (t, s) => t.set(s),
      _386: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _388: o => o.buffer,
      _389: o => o.byteOffset,
      _390: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _391: (b, o) => new DataView(b, o),
      _392: (b, o, l) => new DataView(b, o, l),
      _393: Function.prototype.call.bind(DataView.prototype.getUint8),
      _394: Function.prototype.call.bind(DataView.prototype.setUint8),
      _395: Function.prototype.call.bind(DataView.prototype.getInt8),
      _396: Function.prototype.call.bind(DataView.prototype.setInt8),
      _397: Function.prototype.call.bind(DataView.prototype.getUint16),
      _398: Function.prototype.call.bind(DataView.prototype.setUint16),
      _399: Function.prototype.call.bind(DataView.prototype.getInt16),
      _400: Function.prototype.call.bind(DataView.prototype.setInt16),
      _401: Function.prototype.call.bind(DataView.prototype.getUint32),
      _402: Function.prototype.call.bind(DataView.prototype.setUint32),
      _403: Function.prototype.call.bind(DataView.prototype.getInt32),
      _404: Function.prototype.call.bind(DataView.prototype.setInt32),
      _409: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _410: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _411: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _412: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _413: Function.prototype.call.bind(Number.prototype.toString),
      _414: Function.prototype.call.bind(BigInt.prototype.toString),
      _415: Function.prototype.call.bind(Number.prototype.toString),
      _416: (d, digits) => d.toFixed(digits),
      _454: (x0,x1) => { x0.onerror = x1 },
      _456: (x0,x1) => { x0.onload = x1 },
      _473: x0 => x0.status,
      _478: x0 => x0.responseText,
      _523: (x0,x1) => { x0.title = x1 },
      _544: (x0,x1) => { x0.innerText = x1 },
      _552: x0 => x0.offsetWidth,
      _553: x0 => x0.offsetHeight,
      _554: x0 => x0.style,
      _807: x0 => x0.content,
      _911: (x0,x1) => { x0.target = x1 },
      _938: (x0,x1) => { x0.href = x1 },
      _984: (x0,x1) => { x0.alt = x1 },
      _986: (x0,x1) => { x0.src = x1 },
      _1031: (x0,x1) => { x0.src = x1 },
      _1038: (x0,x1) => { x0.allow = x1 },
      _1162: (x0,x1) => { x0.src = x1 },
      _1192: (x0,x1) => { x0.controls = x1 },
      _1471: (x0,x1) => { x0.htmlFor = x1 },
      _1490: x0 => x0.checked,
      _1491: (x0,x1) => { x0.checked = x1 },
      _1525: (x0,x1) => { x0.name = x1 },
      _1529: (x0,x1) => { x0.placeholder = x1 },
      _1533: (x0,x1) => { x0.required = x1 },
      _1541: (x0,x1) => { x0.type = x1 },
      _1544: x0 => x0.value,
      _1545: (x0,x1) => { x0.value = x1 },
      _1579: (x0,x1) => { x0.disabled = x1 },
      _1594: (x0,x1) => { x0.type = x1 },
      _1836: x0 => x0.width,
      _1837: (x0,x1) => { x0.width = x1 },
      _1838: x0 => x0.height,
      _1839: (x0,x1) => { x0.height = x1 },
      _1894: (x0,x1) => { x0.strokeStyle = x1 },
      _1896: (x0,x1) => { x0.fillStyle = x1 },
      _1908: (x0,x1) => { x0.lineWidth = x1 },
      _1910: (x0,x1) => { x0.lineCap = x1 },
      _2250: () => globalThis.window,
      _2288: x0 => x0.document,
      _2291: x0 => x0.location,
      _2574: x0 => x0.localStorage,
      _2582: x0 => x0.href,
      _2583: (x0,x1) => { x0.href = x1 },
      _2589: x0 => x0.hostname,
      _2593: x0 => x0.pathname,
      _2750: x0 => x0.data,
      _2797: (x0,x1) => { x0.onmessage = x1 },
      _3122: x0 => x0.readyState,
      _3131: x0 => x0.protocol,
      _3135: (x0,x1) => { x0.binaryType = x1 },
      _3138: x0 => x0.code,
      _3139: x0 => x0.reason,
      _4807: x0 => x0.target,
      _4906: x0 => x0.parentNode,
      _4909: x0 => x0.firstChild,
      _4916: (x0,x1) => { x0.textContent = x1 },
      _4920: () => globalThis.document,
      _4980: x0 => x0.documentElement,
      _4992: x0 => x0.referrer,
      _4998: (x0,x1) => { x0.title = x1 },
      _5001: x0 => x0.body,
      _5003: x0 => x0.head,
      _5334: (x0,x1) => { x0.id = x1 },
      _5336: (x0,x1) => { x0.className = x1 },
      _5337: x0 => x0.classList,
      _5358: (x0,x1) => { x0.innerHTML = x1 },
      _9416: (x0,x1) => { x0.alignItems = x1 },
      _9462: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9464: (x0,x1) => { x0.background = x1 },
      _9472: (x0,x1) => { x0.backgroundColor = x1 },
      _9474: (x0,x1) => { x0.backgroundImage = x1 },
      _9478: (x0,x1) => { x0.backgroundPosition = x1 },
      _9490: (x0,x1) => { x0.backgroundSize = x1 },
      _9518: (x0,x1) => { x0.border = x1 },
      _9548: (x0,x1) => { x0.borderBottom = x1 },
      _9634: (x0,x1) => { x0.borderRadius = x1 },
      _9670: (x0,x1) => { x0.bottom = x1 },
      _9674: (x0,x1) => { x0.boxShadow = x1 },
      _9686: (x0,x1) => { x0.boxSizing = x1 },
      _9714: (x0,x1) => { x0.color = x1 },
      _9786: (x0,x1) => { x0.cursor = x1 },
      _9796: (x0,x1) => { x0.display = x1 },
      _9828: (x0,x1) => { x0.flex = x1 },
      _9832: (x0,x1) => { x0.flexDirection = x1 },
      _9836: (x0,x1) => { x0.flexGrow = x1 },
      _9840: (x0,x1) => { x0.flexWrap = x1 },
      _9860: (x0,x1) => { x0.fontFamily = x1 },
      _9872: (x0,x1) => { x0.fontSize = x1 },
      _9908: (x0,x1) => { x0.fontWeight = x1 },
      _9918: (x0,x1) => { x0.gap = x1 },
      _9954: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _9960: (x0,x1) => { x0.height = x1 },
      _10010: (x0,x1) => { x0.justifyContent = x1 },
      _10016: (x0,x1) => { x0.left = x1 },
      _10018: (x0,x1) => { x0.letterSpacing = x1 },
      _10028: (x0,x1) => { x0.lineHeight = x1 },
      _10038: (x0,x1) => { x0.listStyle = x1 },
      _10046: (x0,x1) => { x0.margin = x1 },
      _10054: (x0,x1) => { x0.marginBottom = x1 },
      _10064: (x0,x1) => { x0.marginLeft = x1 },
      _10066: (x0,x1) => { x0.marginRight = x1 },
      _10068: (x0,x1) => { x0.marginTop = x1 },
      _10132: (x0,x1) => { x0.maxWidth = x1 },
      _10136: (x0,x1) => { x0.minHeight = x1 },
      _10142: (x0,x1) => { x0.minWidth = x1 },
      _10154: (x0,x1) => { x0.objectFit = x1 },
      _10188: (x0,x1) => { x0.overflow = x1 },
      _10236: (x0,x1) => { x0.padding = x1 },
      _10244: (x0,x1) => { x0.paddingBottom = x1 },
      _10256: (x0,x1) => { x0.paddingTop = x1 },
      _10274: (x0,x1) => { x0.perspective = x1 },
      _10276: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10284: (x0,x1) => { x0.pointerEvents = x1 },
      _10286: (x0,x1) => { x0.position = x1 },
      _10316: (x0,x1) => { x0.right = x1 },
      _10496: (x0,x1) => { x0.textAlign = x1 },
      _10512: (x0,x1) => { x0.textDecoration = x1 },
      _10578: (x0,x1) => { x0.top = x1 },
      _10582: (x0,x1) => { x0.transform = x1 },
      _10586: (x0,x1) => { x0.transformOrigin = x1 },
      _10588: (x0,x1) => { x0.transformStyle = x1 },
      _10590: (x0,x1) => { x0.transition = x1 },
      _10606: (x0,x1) => { x0.userSelect = x1 },
      _10650: (x0,x1) => { x0.width = x1 },
      _10678: (x0,x1) => { x0.zIndex = x1 },
      _11365: x0 => x0.width,
      _11367: x0 => x0.height,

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
