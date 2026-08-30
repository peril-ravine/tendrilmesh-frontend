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
      _176: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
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
      _237: x0 => x0.flags,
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
      _270: (x0,x1) => x0.getAttribute(x1),
      _271: (x0,x1) => x0.getElementById(x1),
      _272: (x0,x1) => x0.appendChild(x1),
      _273: (x0,x1,x2) => x0.setProperty(x1,x2),
      _274: x0 => x0.remove(),
      _275: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _276: (x0,x1) => x0.getContext(x1),
      _277: x0 => x0.save(),
      _278: x0 => x0.beginPath(),
      _279: (x0,x1,x2) => x0.moveTo(x1,x2),
      _280: (x0,x1,x2) => x0.lineTo(x1,x2),
      _281: x0 => x0.stroke(),
      _282: x0 => x0.restore(),
      _283: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _284: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._284(f,arguments.length,x0) }),
      _285: (x0,x1) => x0.requestAnimationFrame(x1),
      _286: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _287: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _288: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._288(f,arguments.length,x0) }),
      _289: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._289(f,arguments.length,x0) }),
      _290: (x0,x1,x2) => x0.translate(x1,x2),
      _291: (x0,x1) => x0.rotate(x1),
      _292: x0 => x0.fill(),
      _294: (module,f) => finalizeWrapper(f, function() { return module.exports._294(f,arguments.length) }),
      _295: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _296: (module,f) => finalizeWrapper(f, function() { return module.exports._296(f,arguments.length) }),
      _297: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _298: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._298(f,arguments.length,x0) }),
      _299: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._299(f,arguments.length,x0) }),
      _300: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._300(f,arguments.length,x0) }),
      _301: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._301(f,arguments.length,x0) }),
      _302: (x0,x1) => x0.toggle(x1),
      _303: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._303(f,arguments.length,x0) }),
      _304: (x0,x1) => x0.contains(x1),
      _305: (x0,x1) => x0.add(x1),
      _306: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._306(f,arguments.length,x0) }),
      _307: x0 => new BroadcastChannel(x0),
      _308: (x0,x1) => x0.postMessage(x1),
      _309: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._309(f,arguments.length,x0) }),
      _310: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._310(f,arguments.length,x0) }),
      _311: (x0,x1) => x0.remove(x1),
      _312: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._312(f,arguments.length,x0) }),
      _313: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _314: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._314(f,arguments.length,x0) }),
      _315: x0 => x0.getBoundingClientRect(),
      _316: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._316(f,arguments.length,x0) }),
      _317: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._317(f,arguments.length,x0) }),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._320(f,arguments.length,x0) }),
      _321: (x0,x1) => x0.append(x1),
      _322: (x0,x1,x2) => x0.setItem(x1,x2),
      _323: (x0,x1) => x0.getItem(x1),
      _324: (x0,x1) => x0.removeItem(x1),
      _325: (x0,x1,x2) => x0.open(x1,x2),
      _326: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._326(f,arguments.length,x0) }),
      _327: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._327(f,arguments.length,x0) }),
      _334: o => o instanceof Array,
      _344: a => a.length,
      _346: (a, i) => a[i],
      _349: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _352: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _353: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _354: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _355: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _356: o => o instanceof Uint8ClampedArray,
      _357: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _358: o => o instanceof Uint16Array,
      _359: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _360: o => o instanceof Int16Array,
      _361: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _362: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _363: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _364: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _365: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _368: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _369: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _370: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _371: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _372: (a, i) => a.push(i),
      _373: (t, s) => t.set(s),
      _375: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _377: o => o.buffer,
      _378: o => o.byteOffset,
      _379: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _380: (b, o) => new DataView(b, o),
      _381: (b, o, l) => new DataView(b, o, l),
      _382: Function.prototype.call.bind(DataView.prototype.getUint8),
      _383: Function.prototype.call.bind(DataView.prototype.setUint8),
      _384: Function.prototype.call.bind(DataView.prototype.getInt8),
      _385: Function.prototype.call.bind(DataView.prototype.setInt8),
      _386: Function.prototype.call.bind(DataView.prototype.getUint16),
      _387: Function.prototype.call.bind(DataView.prototype.setUint16),
      _388: Function.prototype.call.bind(DataView.prototype.getInt16),
      _389: Function.prototype.call.bind(DataView.prototype.setInt16),
      _390: Function.prototype.call.bind(DataView.prototype.getUint32),
      _391: Function.prototype.call.bind(DataView.prototype.setUint32),
      _392: Function.prototype.call.bind(DataView.prototype.getInt32),
      _393: Function.prototype.call.bind(DataView.prototype.setInt32),
      _398: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _399: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _400: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _401: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _402: Function.prototype.call.bind(Number.prototype.toString),
      _403: Function.prototype.call.bind(BigInt.prototype.toString),
      _404: Function.prototype.call.bind(Number.prototype.toString),
      _443: (x0,x1) => { x0.onerror = x1 },
      _445: (x0,x1) => { x0.onload = x1 },
      _462: x0 => x0.status,
      _467: x0 => x0.responseText,
      _512: (x0,x1) => { x0.title = x1 },
      _533: (x0,x1) => { x0.innerText = x1 },
      _541: x0 => x0.offsetWidth,
      _542: x0 => x0.offsetHeight,
      _543: x0 => x0.style,
      _796: x0 => x0.content,
      _900: (x0,x1) => { x0.target = x1 },
      _927: (x0,x1) => { x0.href = x1 },
      _973: (x0,x1) => { x0.alt = x1 },
      _975: (x0,x1) => { x0.src = x1 },
      _1020: (x0,x1) => { x0.src = x1 },
      _1027: (x0,x1) => { x0.allow = x1 },
      _1151: (x0,x1) => { x0.src = x1 },
      _1181: (x0,x1) => { x0.controls = x1 },
      _1460: (x0,x1) => { x0.htmlFor = x1 },
      _1514: (x0,x1) => { x0.name = x1 },
      _1518: (x0,x1) => { x0.placeholder = x1 },
      _1522: (x0,x1) => { x0.required = x1 },
      _1530: (x0,x1) => { x0.type = x1 },
      _1533: x0 => x0.value,
      _1583: (x0,x1) => { x0.type = x1 },
      _1825: x0 => x0.width,
      _1826: (x0,x1) => { x0.width = x1 },
      _1827: x0 => x0.height,
      _1828: (x0,x1) => { x0.height = x1 },
      _1883: (x0,x1) => { x0.strokeStyle = x1 },
      _1885: (x0,x1) => { x0.fillStyle = x1 },
      _1897: (x0,x1) => { x0.lineWidth = x1 },
      _1899: (x0,x1) => { x0.lineCap = x1 },
      _2239: () => globalThis.window,
      _2281: x0 => x0.location,
      _2564: x0 => x0.localStorage,
      _2572: x0 => x0.href,
      _2573: (x0,x1) => { x0.href = x1 },
      _2579: x0 => x0.hostname,
      _2583: x0 => x0.pathname,
      _2740: x0 => x0.data,
      _2788: (x0,x1) => { x0.onmessage = x1 },
      _3113: x0 => x0.readyState,
      _3122: x0 => x0.protocol,
      _3126: (x0,x1) => { x0.binaryType = x1 },
      _3129: x0 => x0.code,
      _3130: x0 => x0.reason,
      _4798: x0 => x0.target,
      _4897: x0 => x0.parentNode,
      _4900: x0 => x0.firstChild,
      _4907: (x0,x1) => { x0.textContent = x1 },
      _4911: () => globalThis.document,
      _4971: x0 => x0.documentElement,
      _4989: (x0,x1) => { x0.title = x1 },
      _4992: x0 => x0.body,
      _4994: x0 => x0.head,
      _5325: (x0,x1) => { x0.id = x1 },
      _5327: (x0,x1) => { x0.className = x1 },
      _5328: x0 => x0.classList,
      _5349: (x0,x1) => { x0.innerHTML = x1 },
      _9407: (x0,x1) => { x0.alignItems = x1 },
      _9453: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9455: (x0,x1) => { x0.background = x1 },
      _9463: (x0,x1) => { x0.backgroundColor = x1 },
      _9465: (x0,x1) => { x0.backgroundImage = x1 },
      _9469: (x0,x1) => { x0.backgroundPosition = x1 },
      _9481: (x0,x1) => { x0.backgroundSize = x1 },
      _9509: (x0,x1) => { x0.border = x1 },
      _9539: (x0,x1) => { x0.borderBottom = x1 },
      _9625: (x0,x1) => { x0.borderRadius = x1 },
      _9661: (x0,x1) => { x0.bottom = x1 },
      _9665: (x0,x1) => { x0.boxShadow = x1 },
      _9677: (x0,x1) => { x0.boxSizing = x1 },
      _9705: (x0,x1) => { x0.color = x1 },
      _9777: (x0,x1) => { x0.cursor = x1 },
      _9787: (x0,x1) => { x0.display = x1 },
      _9819: (x0,x1) => { x0.flex = x1 },
      _9823: (x0,x1) => { x0.flexDirection = x1 },
      _9827: (x0,x1) => { x0.flexGrow = x1 },
      _9831: (x0,x1) => { x0.flexWrap = x1 },
      _9851: (x0,x1) => { x0.fontFamily = x1 },
      _9863: (x0,x1) => { x0.fontSize = x1 },
      _9899: (x0,x1) => { x0.fontWeight = x1 },
      _9909: (x0,x1) => { x0.gap = x1 },
      _9945: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _9951: (x0,x1) => { x0.height = x1 },
      _10001: (x0,x1) => { x0.justifyContent = x1 },
      _10007: (x0,x1) => { x0.left = x1 },
      _10009: (x0,x1) => { x0.letterSpacing = x1 },
      _10019: (x0,x1) => { x0.lineHeight = x1 },
      _10029: (x0,x1) => { x0.listStyle = x1 },
      _10037: (x0,x1) => { x0.margin = x1 },
      _10045: (x0,x1) => { x0.marginBottom = x1 },
      _10055: (x0,x1) => { x0.marginLeft = x1 },
      _10059: (x0,x1) => { x0.marginTop = x1 },
      _10123: (x0,x1) => { x0.maxWidth = x1 },
      _10127: (x0,x1) => { x0.minHeight = x1 },
      _10133: (x0,x1) => { x0.minWidth = x1 },
      _10145: (x0,x1) => { x0.objectFit = x1 },
      _10179: (x0,x1) => { x0.overflow = x1 },
      _10227: (x0,x1) => { x0.padding = x1 },
      _10235: (x0,x1) => { x0.paddingBottom = x1 },
      _10247: (x0,x1) => { x0.paddingTop = x1 },
      _10265: (x0,x1) => { x0.perspective = x1 },
      _10267: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10275: (x0,x1) => { x0.pointerEvents = x1 },
      _10277: (x0,x1) => { x0.position = x1 },
      _10307: (x0,x1) => { x0.right = x1 },
      _10487: (x0,x1) => { x0.textAlign = x1 },
      _10503: (x0,x1) => { x0.textDecoration = x1 },
      _10569: (x0,x1) => { x0.top = x1 },
      _10573: (x0,x1) => { x0.transform = x1 },
      _10577: (x0,x1) => { x0.transformOrigin = x1 },
      _10579: (x0,x1) => { x0.transformStyle = x1 },
      _10581: (x0,x1) => { x0.transition = x1 },
      _10597: (x0,x1) => { x0.userSelect = x1 },
      _10641: (x0,x1) => { x0.width = x1 },
      _10669: (x0,x1) => { x0.zIndex = x1 },
      _11356: x0 => x0.width,
      _11358: x0 => x0.height,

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
