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
      _277: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._277(f,arguments.length,x0) }),
      _278: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._278(f,arguments.length,x0) }),
      _279: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._279(f,arguments.length,x0) }),
      _280: x0 => x0.stopPropagation(),
      _281: (x0,x1) => x0.confirm(x1),
      _282: (x0,x1,x2) => x0.setData(x1,x2),
      _283: (x0,x1) => x0.getData(x1),
      _284: (x0,x1) => x0.querySelectorAll(x1),
      _285: (x0,x1) => x0.item(x1),
      _286: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._286(f,arguments.length,x0) }),
      _287: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._287(f,arguments.length,x0) }),
      _288: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._288(f,arguments.length,x0) }),
      _289: (x0,x1) => x0.querySelector(x1),
      _290: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._290(f,arguments.length,x0) }),
      _291: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._291(f,arguments.length,x0) }),
      _292: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._292(f,arguments.length,x0) }),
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
      _314: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._314(f,arguments.length,x0) }),
      _315: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._315(f,arguments.length,x0) }),
      _316: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._316(f,arguments.length,x0) }),
      _317: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._317(f,arguments.length,x0) }),
      _318: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._318(f,arguments.length,x0) }),
      _319: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._319(f,arguments.length,x0) }),
      _320: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._320(f,arguments.length,x0) }),
      _321: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._321(f,arguments.length,x0) }),
      _322: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._322(f,arguments.length,x0) }),
      _323: (x0,x1) => ({method: x0,headers: x1}),
      _324: (x0,x1,x2) => x0.fetch(x1,x2),
      _325: x0 => x0.blob(),
      _326: x0 => globalThis.URL.createObjectURL(x0),
      _327: x0 => x0.click(),
      _328: x0 => globalThis.URL.revokeObjectURL(x0),
      _329: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._329(f,arguments.length,x0) }),
      _330: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._330(f,arguments.length,x0) }),
      _331: (x0,x1) => x0.prepend(x1),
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
      _345: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._345(f,arguments.length,x0) }),
      _346: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._346(f,arguments.length,x0) }),
      _347: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._347(f,arguments.length,x0) }),
      _348: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._348(f,arguments.length,x0) }),
      _349: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._349(f,arguments.length,x0) }),
      _350: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._350(f,arguments.length,x0) }),
      _351: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._351(f,arguments.length,x0) }),
      _352: (x0,x1) => x0.getItem(x1),
      _353: (x0,x1,x2) => x0.setItem(x1,x2),
      _354: (x0,x1,x2,x3,x4,x5) => x0.arc(x1,x2,x3,x4,x5),
      _355: (x0,x1,x2,x3,x4) => x0.strokeRect(x1,x2,x3,x4),
      _356: x0 => x0.stroke(),
      _357: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _358: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _359: (x0,x1) => x0.item(x1),
      _360: (x0,x1,x2) => x0.toggle(x1,x2),
      _361: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._361(f,arguments.length,x0) }),
      _362: x0 => x0.reset(),
      _363: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._363(f,arguments.length,x0) }),
      _364: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._364(f,arguments.length,x0) }),
      _365: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._365(f,arguments.length,x0) }),
      _366: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._366(f,arguments.length,x0) }),
      _367: x0 => x0.focus(),
      _368: (x0,x1) => x0.getAttribute(x1),
      _369: (x0,x1) => x0.contains(x1),
      _370: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._370(f,arguments.length,x0) }),
      _371: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _372: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._372(f,arguments.length,x0) }),
      _373: (x0,x1) => x0.prompt(x1),
      _374: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._374(f,arguments.length,x0) }),
      _375: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._375(f,arguments.length,x0) }),
      _376: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._376(f,arguments.length,x0) }),
      _377: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._377(f,arguments.length,x0) }),
      _378: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._378(f,arguments.length,x0) }),
      _379: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._379(f,arguments.length,x0) }),
      _380: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._380(f,arguments.length,x0) }),
      _381: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._381(f,arguments.length,x0) }),
      _382: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._382(f,arguments.length,x0) }),
      _383: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._383(f,arguments.length,x0) }),
      _384: (x0,x1) => x0.namedItem(x1),
      _385: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._385(f,arguments.length,x0) }),
      _386: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._386(f,arguments.length,x0) }),
      _387: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._387(f,arguments.length,x0) }),
      _388: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._388(f,arguments.length,x0) }),
      _389: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._389(f,arguments.length,x0) }),
      _390: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._390(f,arguments.length,x0) }),
      _391: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._391(f,arguments.length,x0) }),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._393(f,arguments.length,x0) }),
      _394: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._394(f,arguments.length,x0) }),
      _395: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._395(f,arguments.length,x0) }),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
      _397: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._397(f,arguments.length,x0) }),
      _398: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._398(f,arguments.length,x0) }),
      _399: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._399(f,arguments.length,x0) }),
      _400: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._400(f,arguments.length,x0) }),
      _401: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._401(f,arguments.length,x0) }),
      _402: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._402(f,arguments.length,x0) }),
      _403: x0 => new MessageEvent(x0),
      _404: (x0,x1) => x0.dispatchEvent(x1),
      _405: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._405(f,arguments.length,x0) }),
      _406: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._406(f,arguments.length,x0) }),
      _407: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._407(f,arguments.length,x0) }),
      _408: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._408(f,arguments.length,x0) }),
      _409: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._409(f,arguments.length,x0) }),
      _410: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._410(f,arguments.length,x0) }),
      _411: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._411(f,arguments.length,x0) }),
      _412: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._412(f,arguments.length,x0) }),
      _413: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._413(f,arguments.length,x0) }),
      _414: (x0,x1,x2) => x0.prompt(x1,x2),
      _417: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._417(f,arguments.length,x0) }),
      _418: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._418(f,arguments.length,x0) }),
      _419: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._419(f,arguments.length,x0) }),
      _420: (x0,x1) => x0.alert(x1),
      _421: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._421(f,arguments.length,x0) }),
      _422: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._422(f,arguments.length,x0) }),
      _423: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._423(f,arguments.length,x0) }),
      _424: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._424(f,arguments.length,x0) }),
      _425: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._425(f,arguments.length,x0) }),
      _426: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._426(f,arguments.length,x0) }),
      _430: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._430(f,arguments.length,x0) }),
      _431: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._431(f,arguments.length,x0) }),
      _432: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._432(f,arguments.length,x0) }),
      _433: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._433(f,arguments.length,x0) }),
      _434: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._434(f,arguments.length,x0) }),
      _435: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._435(f,arguments.length,x0) }),
      _436: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._436(f,arguments.length,x0) }),
      _437: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._437(f,arguments.length,x0) }),
      _438: (x0,x1) => x0.removeChild(x1),
      _439: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._439(f,arguments.length,x0) }),
      _440: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._440(f,arguments.length,x0) }),
      _441: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._441(f,arguments.length,x0) }),
      _442: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._442(f,arguments.length,x0) }),
      _443: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._443(f,arguments.length,x0) }),
      _444: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._444(f,arguments.length,x0) }),
      _445: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._445(f,arguments.length,x0) }),
      _446: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._446(f,arguments.length,x0) }),
      _447: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._447(f,arguments.length,x0) }),
      _448: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._448(f,arguments.length,x0) }),
      _449: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._449(f,arguments.length,x0) }),
      _450: x0 => new BroadcastChannel(x0),
      _451: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._451(f,arguments.length,x0) }),
      _452: (x0,x1) => x0.postMessage(x1),
      _454: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _455: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._455(f,arguments.length,x0) }),
      _456: (x0,x1) => x0.closest(x1),
      _457: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._457(f,arguments.length,x0) }),
      _458: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._458(f,arguments.length,x0) }),
      _459: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._459(f,arguments.length,x0) }),
      _460: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._460(f,arguments.length,x0) }),
      _461: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._461(f,arguments.length,x0) }),
      _462: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._462(f,arguments.length,x0) }),
      _463: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._463(f,arguments.length,x0) }),
      _464: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._464(f,arguments.length,x0) }),
      _465: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._465(f,arguments.length,x0) }),
      _466: (x0,x1,x2) => x0.setProperty(x1,x2),
      _467: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._467(f,arguments.length,x0) }),
      _468: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._468(f,arguments.length,x0) }),
      _469: (x0,x1) => x0.requestAnimationFrame(x1),
      _470: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._470(f,arguments.length,x0) }),
      _471: (x0,x1) => x0.cancelAnimationFrame(x1),
      _472: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._472(f,arguments.length,x0) }),
      _473: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._473(f,arguments.length,x0) }),
      _474: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._474(f,arguments.length,x0) }),
      _475: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._475(f,arguments.length,x0) }),
      _476: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._476(f,arguments.length,x0) }),
      _477: (x0,x1) => x0.removeAttribute(x1),
      _478: (x0,x1) => x0.toggle(x1),
      _479: x0 => x0.save(),
      _480: x0 => x0.clip(),
      _481: x0 => x0.restore(),
      _482: (x0,x1) => x0.hasAttribute(x1),
      _483: (x0,x1) => x0.remove(x1),
      _484: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _485: (x0,x1,x2,x3,x4,x5) => x0.roundRect(x1,x2,x3,x4,x5),
      _486: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._486(f,arguments.length,x0) }),
      _487: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._487(f,arguments.length,x0) }),
      _488: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._488(f,arguments.length,x0) }),
      _489: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._489(f,arguments.length,x0) }),
      _490: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._490(f,arguments.length,x0) }),
      _491: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._491(f,arguments.length,x0) }),
      _492: (x0,x1) => x0.removeItem(x1),
      _493: x0 => x0.reload(),
      _494: x0 => x0.print(),
      _495: (x0,x1) => x0.querySelectorAll(x1),
      _496: () => new XMLHttpRequest(),
      _499: (x0,x1,x2) => x0.setRequestHeader(x1,x2),
      _500: (x0,x1) => x0.send(x1),
      _501: x0 => x0.send(),
      _503: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._503(f,arguments.length,x0) }),
      _504: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._504(f,arguments.length,x0) }),
      _505: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      _506: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      _510: (x0,x1) => new WebSocket(x0,x1),
      _511: (x0,x1) => x0.send(x1),
      _512: (x0,x1,x2) => x0.close(x1,x2),
      _514: x0 => x0.close(),
      _515: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._515(f,arguments.length,x0) }),
      _516: x0 => x0.disconnect(),
      _517: (module,f) => finalizeWrapper(f, function(x0,x1) { return module.exports._517(f,arguments.length,x0,x1) }),
      _518: x0 => new MutationObserver(x0),
      _519: () => ({}),
      _520: (x0,x1,x2) => x0.observe(x1,x2),
      _521: x0 => x0.getBoundingClientRect(),
      _522: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._522(f,arguments.length,x0) }),
      _523: (x0,x1) => x0.setPointerCapture(x1),
      _524: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._524(f,arguments.length,x0) }),
      _525: (x0,x1) => x0.hasPointerCapture(x1),
      _526: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._526(f,arguments.length,x0) }),
      _527: (x0,x1) => x0.setLineDash(x1),
      _528: (x0,x1,x2) => x0.translate(x1,x2),
      _529: (x0,x1) => x0.rotate(x1),
      _530: (x0,x1,x2,x3,x4,x5,x6) => x0.bezierCurveTo(x1,x2,x3,x4,x5,x6),
      _531: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._531(f,arguments.length,x0) }),
      _532: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._532(f,arguments.length,x0) }),
      _533: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._533(f,arguments.length,x0) }),
      _534: (x0,x1) => x0.contains(x1),
      _535: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._535(f,arguments.length,x0) }),
      _536: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._536(f,arguments.length,x0) }),
      _537: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._537(f,arguments.length,x0) }),
      _538: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._538(f,arguments.length,x0) }),
      _539: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _540: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._540(f,arguments.length,x0) }),
      _541: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._541(f,arguments.length,x0) }),
      _542: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._542(f,arguments.length,x0) }),
      _543: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._543(f,arguments.length,x0) }),
      _544: (module,f) => finalizeWrapper(f, function() { return module.exports._544(f,arguments.length) }),
      _545: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _546: (module,f) => finalizeWrapper(f, function() { return module.exports._546(f,arguments.length) }),
      _547: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._547(f,arguments.length,x0) }),
      _551: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._551(f,arguments.length,x0) }),
      _552: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._552(f,arguments.length,x0) }),
      _553: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._553(f,arguments.length,x0) }),
      _554: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._554(f,arguments.length,x0) }),
      _555: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._555(f,arguments.length,x0) }),
      _556: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._556(f,arguments.length,x0) }),
      _557: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._557(f,arguments.length,x0) }),
      _558: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._558(f,arguments.length,x0) }),
      _559: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._559(f,arguments.length,x0) }),
      _560: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._560(f,arguments.length,x0) }),
      _561: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._561(f,arguments.length,x0) }),
      _562: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._562(f,arguments.length,x0) }),
      _563: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._563(f,arguments.length,x0) }),
      _564: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._564(f,arguments.length,x0) }),
      _565: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._565(f,arguments.length,x0) }),
      _566: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._566(f,arguments.length,x0) }),
      _567: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._567(f,arguments.length,x0) }),
      _568: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._568(f,arguments.length,x0) }),
      _569: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._569(f,arguments.length,x0) }),
      _570: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._570(f,arguments.length,x0) }),
      _571: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._571(f,arguments.length,x0) }),
      _572: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._572(f,arguments.length,x0) }),
      _573: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._573(f,arguments.length,x0) }),
      _574: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._574(f,arguments.length,x0) }),
      _575: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._575(f,arguments.length,x0) }),
      _576: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._576(f,arguments.length,x0) }),
      _577: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._577(f,arguments.length,x0) }),
      _578: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._578(f,arguments.length,x0) }),
      _579: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._579(f,arguments.length,x0) }),
      _580: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._580(f,arguments.length,x0) }),
      _581: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._581(f,arguments.length,x0) }),
      _582: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._582(f,arguments.length,x0) }),
      _583: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._583(f,arguments.length,x0) }),
      _584: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._584(f,arguments.length,x0) }),
      _585: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._585(f,arguments.length,x0) }),
      _586: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._586(f,arguments.length,x0) }),
      _587: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._587(f,arguments.length,x0) }),
      _588: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._588(f,arguments.length,x0) }),
      _589: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _590: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._590(f,arguments.length,x0) }),
      _591: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._591(f,arguments.length,x0) }),
      _592: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._592(f,arguments.length,x0) }),
      _593: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._593(f,arguments.length,x0) }),
      _594: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._594(f,arguments.length,x0) }),
      _595: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._595(f,arguments.length,x0) }),
      _596: (x0,x1,x2) => x0.scale(x1,x2),
      _597: (x0,x1) => x0.getComputedStyle(x1),
      _598: (x0,x1) => x0.getPropertyValue(x1),
      _599: x0 => x0.play(),
      _600: x0 => x0.pause(),
      _601: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._601(f,arguments.length,x0) }),
      _602: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._602(f,arguments.length,x0) }),
      _603: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._603(f,arguments.length,x0) }),
      _604: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._604(f,arguments.length,x0) }),
      _605: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._605(f,arguments.length,x0) }),
      _606: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._606(f,arguments.length,x0) }),
      _607: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._607(f,arguments.length,x0) }),
      _608: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._608(f,arguments.length,x0) }),
      _609: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._609(f,arguments.length,x0) }),
      _610: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _611: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._611(f,arguments.length,x0) }),
      _612: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._612(f,arguments.length,x0) }),
      _613: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._613(f,arguments.length,x0) }),
      _614: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._614(f,arguments.length,x0) }),
      _615: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._615(f,arguments.length,x0) }),
      _616: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._616(f,arguments.length,x0) }),
      _617: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._617(f,arguments.length,x0) }),
      _618: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._618(f,arguments.length,x0) }),
      _619: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._619(f,arguments.length,x0) }),
      _620: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._620(f,arguments.length,x0) }),
      _621: (x0,x1) => x0.removeProperty(x1),
      _622: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._622(f,arguments.length,x0) }),
      _623: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._623(f,arguments.length,x0) }),
      _624: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._624(f,arguments.length,x0) }),
      _625: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._625(f,arguments.length,x0) }),
      _626: x0 => x0.scrollIntoView(),
      _627: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._627(f,arguments.length,x0) }),
      _628: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._628(f,arguments.length,x0) }),
      _629: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._629(f,arguments.length,x0) }),
      _630: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._630(f,arguments.length,x0) }),
      _631: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._631(f,arguments.length,x0) }),
      _632: x0 => ({once: x0}),
      _633: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._633(f,arguments.length,x0) }),
      _634: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._634(f,arguments.length,x0) }),
      _635: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._635(f,arguments.length,x0) }),
      _636: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._636(f,arguments.length,x0) }),
      _637: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._637(f,arguments.length,x0) }),
      _638: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._638(f,arguments.length,x0) }),
      _639: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._639(f,arguments.length,x0) }),
      _640: x0 => new CustomEvent(x0),
      _641: (x0,x1,x2) => x0.open(x1,x2),
      _642: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._642(f,arguments.length,x0) }),
      _643: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._643(f,arguments.length,x0) }),
      _644: () => new FormData(),
      _645: (x0,x1,x2) => x0.append(x1,x2),
      _646: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._646(f,arguments.length,x0) }),
      _647: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._647(f,arguments.length,x0) }),
      _651: o => o instanceof Array,
      _661: a => a.length,
      _663: (a, i) => a[i],
      _666: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _669: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _670: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _671: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _672: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _673: o => o instanceof Uint8ClampedArray,
      _674: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _675: o => o instanceof Uint16Array,
      _676: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _677: o => o instanceof Int16Array,
      _678: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _679: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _680: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _681: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _682: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _685: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _686: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _687: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _688: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _689: (a, i) => a.push(i),
      _690: (t, s) => t.set(s),
      _692: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _694: o => o.buffer,
      _695: o => o.byteOffset,
      _696: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _697: (b, o) => new DataView(b, o),
      _698: (b, o, l) => new DataView(b, o, l),
      _699: Function.prototype.call.bind(DataView.prototype.getUint8),
      _700: Function.prototype.call.bind(DataView.prototype.setUint8),
      _701: Function.prototype.call.bind(DataView.prototype.getInt8),
      _702: Function.prototype.call.bind(DataView.prototype.setInt8),
      _703: Function.prototype.call.bind(DataView.prototype.getUint16),
      _704: Function.prototype.call.bind(DataView.prototype.setUint16),
      _705: Function.prototype.call.bind(DataView.prototype.getInt16),
      _706: Function.prototype.call.bind(DataView.prototype.setInt16),
      _707: Function.prototype.call.bind(DataView.prototype.getUint32),
      _708: Function.prototype.call.bind(DataView.prototype.setUint32),
      _709: Function.prototype.call.bind(DataView.prototype.getInt32),
      _710: Function.prototype.call.bind(DataView.prototype.setInt32),
      _715: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _716: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _717: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _718: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _719: Function.prototype.call.bind(Number.prototype.toString),
      _720: Function.prototype.call.bind(BigInt.prototype.toString),
      _721: Function.prototype.call.bind(Number.prototype.toString),
      _722: (d, digits) => d.toFixed(digits),
      _725: (d, precision) => d.toPrecision(precision),
      _760: (x0,x1) => { x0.onerror = x1 },
      _762: (x0,x1) => { x0.onload = x1 },
      _779: x0 => x0.status,
      _784: x0 => x0.responseText,
      _827: (x0,x1) => { x0.title = x1 },
      _842: (x0,x1) => { x0.draggable = x1 },
      _848: (x0,x1) => { x0.innerText = x1 },
      _856: x0 => x0.offsetWidth,
      _857: x0 => x0.offsetHeight,
      _858: x0 => x0.style,
      _999: (x0,x1) => { x0.onwheel = x1 },
      _1021: (x0,x1) => { x0.onpointerdown = x1 },
      _1023: (x0,x1) => { x0.onpointermove = x1 },
      _1055: x0 => x0.dataset,
      _1061: (x0,x1) => { x0.tabIndex = x1 },
      _1062: (x0,x1) => x0[x1],
      _1063: (x0,x1,x2) => { x0[x1] = x2 },
      _1111: x0 => x0.content,
      _1215: (x0,x1) => { x0.target = x1 },
      _1217: (x0,x1) => { x0.download = x1 },
      _1221: (x0,x1) => { x0.rel = x1 },
      _1242: (x0,x1) => { x0.href = x1 },
      _1288: (x0,x1) => { x0.alt = x1 },
      _1290: (x0,x1) => { x0.src = x1 },
      _1314: (x0,x1) => { x0.loading = x1 },
      _1335: (x0,x1) => { x0.src = x1 },
      _1342: (x0,x1) => { x0.allow = x1 },
      _1464: (x0,x1) => { x0.src = x1 },
      _1472: (x0,x1) => { x0.preload = x1 },
      _1476: x0 => x0.currentTime,
      _1477: (x0,x1) => { x0.currentTime = x1 },
      _1478: x0 => x0.duration,
      _1479: x0 => x0.paused,
      _1494: (x0,x1) => { x0.controls = x1 },
      _1714: (x0,x1) => { x0.colSpan = x1 },
      _1768: x0 => x0.elements,
      _1772: (x0,x1) => { x0.htmlFor = x1 },
      _1784: (x0,x1) => { x0.accept = x1 },
      _1788: (x0,x1) => { x0.autocomplete = x1 },
      _1791: x0 => x0.checked,
      _1792: (x0,x1) => { x0.checked = x1 },
      _1796: (x0,x1) => { x0.disabled = x1 },
      _1798: x0 => x0.files,
      _1816: (x0,x1) => { x0.max = x1 },
      _1818: (x0,x1) => { x0.maxLength = x1 },
      _1820: (x0,x1) => { x0.min = x1 },
      _1825: x0 => x0.name,
      _1826: (x0,x1) => { x0.name = x1 },
      _1830: (x0,x1) => { x0.placeholder = x1 },
      _1834: (x0,x1) => { x0.required = x1 },
      _1840: (x0,x1) => { x0.step = x1 },
      _1841: x0 => x0.type,
      _1842: (x0,x1) => { x0.type = x1 },
      _1845: x0 => x0.value,
      _1846: (x0,x1) => { x0.value = x1 },
      _1857: x0 => x0.selectionStart,
      _1880: (x0,x1) => { x0.disabled = x1 },
      _1895: (x0,x1) => { x0.type = x1 },
      _1935: x0 => x0.value,
      _1936: (x0,x1) => { x0.value = x1 },
      _1954: (x0,x1) => { x0.selected = x1 },
      _1956: (x0,x1) => { x0.value = x1 },
      _1958: (x0,x1) => { x0.text = x1 },
      _1976: (x0,x1) => { x0.maxLength = x1 },
      _1979: x0 => x0.name,
      _1980: (x0,x1) => { x0.name = x1 },
      _1982: (x0,x1) => { x0.placeholder = x1 },
      _1986: (x0,x1) => { x0.required = x1 },
      _1988: (x0,x1) => { x0.rows = x1 },
      _1994: x0 => x0.value,
      _1995: (x0,x1) => { x0.value = x1 },
      _2117: x0 => x0.content,
      _2137: x0 => x0.width,
      _2138: (x0,x1) => { x0.width = x1 },
      _2139: x0 => x0.height,
      _2140: (x0,x1) => { x0.height = x1 },
      _2186: (x0,x1) => { x0.strokeStyle = x1 },
      _2188: (x0,x1) => { x0.fillStyle = x1 },
      _2200: (x0,x1) => { x0.lineWidth = x1 },
      _2202: (x0,x1) => { x0.lineCap = x1 },
      _2210: (x0,x1) => { x0.font = x1 },
      _2212: (x0,x1) => { x0.textAlign = x1 },
      _2214: (x0,x1) => { x0.textBaseline = x1 },
      _2518: (x0,x1) => { x0.dropEffect = x1 },
      _2520: (x0,x1) => { x0.effectAllowed = x1 },
      _2535: x0 => x0.dataTransfer,
      _2539: () => globalThis.window,
      _2573: x0 => x0.document,
      _2576: x0 => x0.location,
      _2577: x0 => x0.history,
      _2604: x0 => x0.scrollY,
      _2611: x0 => x0.devicePixelRatio,
      _2854: x0 => x0.performance,
      _2859: x0 => x0.localStorage,
      _2866: x0 => x0.href,
      _2867: (x0,x1) => { x0.href = x1 },
      _2873: x0 => x0.hostname,
      _2877: x0 => x0.pathname,
      _2881: x0 => x0.hash,
      _3033: x0 => x0.data,
      _3080: (x0,x1) => { x0.onmessage = x1 },
      _3405: x0 => x0.readyState,
      _3414: x0 => x0.protocol,
      _3418: (x0,x1) => { x0.binaryType = x1 },
      _3421: x0 => x0.code,
      _3422: x0 => x0.reason,
      _5089: x0 => x0.type,
      _5090: x0 => x0.target,
      _5139: x0 => x0.length,
      _5141: x0 => x0.length,
      _5145: (x0,x1) => { x0.childList = x1 },
      _5151: (x0,x1) => { x0.subtree = x1 },
      _5177: x0 => x0.nodeType,
      _5180: x0 => x0.isConnected,
      _5182: x0 => x0.parentNode,
      _5183: x0 => x0.parentElement,
      _5184: x0 => x0.childNodes,
      _5185: x0 => x0.firstChild,
      _5192: (x0,x1) => { x0.textContent = x1 },
      _5196: () => globalThis.document,
      _5253: x0 => x0.documentElement,
      _5255: x0 => x0.scrollingElement,
      _5265: x0 => x0.referrer,
      _5269: x0 => x0.readyState,
      _5271: (x0,x1) => { x0.title = x1 },
      _5274: x0 => x0.body,
      _5276: x0 => x0.head,
      _5317: x0 => x0.activeElement,
      _5597: x0 => x0.tagName,
      _5599: (x0,x1) => { x0.id = x1 },
      _5601: (x0,x1) => { x0.className = x1 },
      _5602: x0 => x0.classList,
      _5608: x0 => x0.scrollTop,
      _5609: (x0,x1) => { x0.scrollTop = x1 },
      _5613: x0 => x0.scrollHeight,
      _5616: x0 => x0.clientWidth,
      _5617: x0 => x0.clientHeight,
      _5622: x0 => x0.innerHTML,
      _5623: (x0,x1) => { x0.innerHTML = x1 },
      _5626: x0 => x0.children,
      _5628: x0 => x0.lastElementChild,
      _5928: x0 => x0.clientX,
      _5929: x0 => x0.clientY,
      _5995: x0 => x0.deltaY,
      _6027: x0 => x0.key,
      _6028: x0 => x0.code,
      _6163: x0 => x0.pointerId,
      _7140: x0 => x0.length,
      _7648: x0 => x0.ok,
      _9666: (x0,x1) => { x0.cssText = x1 },
      _9674: (x0,x1) => { x0.alignItems = x1 },
      _9720: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9722: (x0,x1) => { x0.background = x1 },
      _9730: (x0,x1) => { x0.backgroundColor = x1 },
      _9732: (x0,x1) => { x0.backgroundImage = x1 },
      _9736: (x0,x1) => { x0.backgroundPosition = x1 },
      _9748: (x0,x1) => { x0.backgroundSize = x1 },
      _9776: (x0,x1) => { x0.border = x1 },
      _9806: (x0,x1) => { x0.borderBottom = x1 },
      _9880: (x0,x1) => { x0.borderLeft = x1 },
      _9892: (x0,x1) => { x0.borderRadius = x1 },
      _9894: (x0,x1) => { x0.borderRight = x1 },
      _9912: (x0,x1) => { x0.borderTop = x1 },
      _9928: (x0,x1) => { x0.bottom = x1 },
      _9932: (x0,x1) => { x0.boxShadow = x1 },
      _9944: (x0,x1) => { x0.boxSizing = x1 },
      _9972: (x0,x1) => { x0.color = x1 },
      _10044: (x0,x1) => { x0.cursor = x1 },
      _10053: x0 => x0.display,
      _10054: (x0,x1) => { x0.display = x1 },
      _10086: (x0,x1) => { x0.flex = x1 },
      _10090: (x0,x1) => { x0.flexDirection = x1 },
      _10094: (x0,x1) => { x0.flexGrow = x1 },
      _10096: (x0,x1) => { x0.flexShrink = x1 },
      _10098: (x0,x1) => { x0.flexWrap = x1 },
      _10118: (x0,x1) => { x0.fontFamily = x1 },
      _10130: (x0,x1) => { x0.fontSize = x1 },
      _10166: (x0,x1) => { x0.fontWeight = x1 },
      _10176: (x0,x1) => { x0.gap = x1 },
      _10212: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10217: x0 => x0.height,
      _10218: (x0,x1) => { x0.height = x1 },
      _10250: (x0,x1) => { x0.inset = x1 },
      _10268: (x0,x1) => { x0.justifyContent = x1 },
      _10274: (x0,x1) => { x0.left = x1 },
      _10276: (x0,x1) => { x0.letterSpacing = x1 },
      _10286: (x0,x1) => { x0.lineHeight = x1 },
      _10296: (x0,x1) => { x0.listStyle = x1 },
      _10302: (x0,x1) => { x0.listStyleType = x1 },
      _10304: (x0,x1) => { x0.margin = x1 },
      _10312: (x0,x1) => { x0.marginBottom = x1 },
      _10322: (x0,x1) => { x0.marginLeft = x1 },
      _10324: (x0,x1) => { x0.marginRight = x1 },
      _10326: (x0,x1) => { x0.marginTop = x1 },
      _10384: (x0,x1) => { x0.maxHeight = x1 },
      _10390: (x0,x1) => { x0.maxWidth = x1 },
      _10394: (x0,x1) => { x0.minHeight = x1 },
      _10400: (x0,x1) => { x0.minWidth = x1 },
      _10412: (x0,x1) => { x0.objectFit = x1 },
      _10430: (x0,x1) => { x0.opacity = x1 },
      _10446: (x0,x1) => { x0.overflow = x1 },
      _10480: (x0,x1) => { x0.overflowY = x1 },
      _10494: (x0,x1) => { x0.padding = x1 },
      _10502: (x0,x1) => { x0.paddingBottom = x1 },
      _10514: (x0,x1) => { x0.paddingTop = x1 },
      _10532: (x0,x1) => { x0.perspective = x1 },
      _10534: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10542: (x0,x1) => { x0.pointerEvents = x1 },
      _10544: (x0,x1) => { x0.position = x1 },
      _10574: (x0,x1) => { x0.right = x1 },
      _10754: (x0,x1) => { x0.textAlign = x1 },
      _10770: (x0,x1) => { x0.textDecoration = x1 },
      _10810: (x0,x1) => { x0.textOverflow = x1 },
      _10822: (x0,x1) => { x0.textTransform = x1 },
      _10836: (x0,x1) => { x0.top = x1 },
      _10840: (x0,x1) => { x0.transform = x1 },
      _10844: (x0,x1) => { x0.transformOrigin = x1 },
      _10846: (x0,x1) => { x0.transformStyle = x1 },
      _10848: (x0,x1) => { x0.transition = x1 },
      _10864: (x0,x1) => { x0.userSelect = x1 },
      _10900: (x0,x1) => { x0.whiteSpace = x1 },
      _10908: (x0,x1) => { x0.width = x1 },
      _10936: (x0,x1) => { x0.zIndex = x1 },
      _11276: x0 => x0.name,
      _11611: x0 => x0.top,
      _11614: x0 => x0.left,
      _11621: x0 => x0.width,
      _11623: x0 => x0.height,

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
