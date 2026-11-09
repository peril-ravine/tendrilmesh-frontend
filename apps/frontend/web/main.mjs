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
      _273: (x0,x1,x2) => x0.addEventListener(x1,x2),
      _276: (x0,x1) => x0.append(x1),
      _277: (x0,x1) => x0.querySelectorAll(x1),
      _278: (x0,x1) => x0.item(x1),
      _279: (x0,x1) => x0.confirm(x1),
      _290: (x0,x1) => x0.querySelector(x1),
      _291: (x0,x1) => x0.alert(x1),
      _301: (x0,x1) => x0.item(x1),
      _303: (x0,x1,x2) => x0.insertBefore(x1,x2),
      _312: (x0,x1) => x0.namedItem(x1),
      _313: x0 => x0.reset(),
      _333: (x0,x1) => x0.dispatchEvent(x1),
      _343: (x0,x1,x2) => x0.prompt(x1,x2),
      _364: (x0,x1) => x0.getElementById(x1),
      _382: x0 => new BroadcastChannel(x0),
      _384: (x0,x1) => x0.postMessage(x1),
      _386: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._386(f,arguments.length,x0) }),
      _387: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._387(f,arguments.length,x0) }),
      _388: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._388(f,arguments.length,x0) }),
      _389: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._389(f,arguments.length,x0) }),
      _390: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._390(f,arguments.length,x0) }),
      _391: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._391(f,arguments.length,x0) }),
      _392: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._392(f,arguments.length,x0) }),
      _393: (x0,x1) => x0.getAttribute(x1),
      _394: (x0,x1,x2) => x0.setProperty(x1,x2),
      _395: (x0,x1,x2) => x0.setAttribute(x1,x2),
      _396: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._396(f,arguments.length,x0) }),
      _397: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      _398: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._398(f,arguments.length,x0) }),
      _399: (x0,x1) => x0.closest(x1),
      _400: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._400(f,arguments.length,x0) }),
      _401: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._401(f,arguments.length,x0) }),
      _402: (x0,x1,x2) => x0.toggle(x1,x2),
      _403: (x0,x1) => x0.getContext(x1),
      _404: x0 => x0.save(),
      _405: x0 => x0.beginPath(),
      _406: (x0,x1,x2) => x0.moveTo(x1,x2),
      _407: (x0,x1,x2) => x0.lineTo(x1,x2),
      _408: x0 => x0.stroke(),
      _409: x0 => x0.restore(),
      _410: (x0,x1,x2,x3,x4) => x0.fillRect(x1,x2,x3,x4),
      _411: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._411(f,arguments.length,x0) }),
      _412: (x0,x1) => x0.requestAnimationFrame(x1),
      _413: (x0,x1,x2,x3,x4) => x0.clearRect(x1,x2,x3,x4),
      _414: (x0,x1,x2,x3,x4) => x0.quadraticCurveTo(x1,x2,x3,x4),
      _415: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._415(f,arguments.length,x0) }),
      _416: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._416(f,arguments.length,x0) }),
      _417: (x0,x1,x2) => x0.translate(x1,x2),
      _418: (x0,x1) => x0.rotate(x1),
      _419: x0 => x0.fill(),
      _421: (module,f) => finalizeWrapper(f, function() { return module.exports._421(f,arguments.length) }),
      _422: (x0,x1,x2) => x0.setTimeout(x1,x2),
      _423: (module,f) => finalizeWrapper(f, function() { return module.exports._423(f,arguments.length) }),
      _424: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._424(f,arguments.length,x0) }),
      _428: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._428(f,arguments.length,x0) }),
      _429: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._429(f,arguments.length,x0) }),
      _430: (x0,x1) => x0.toggle(x1),
      _431: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._431(f,arguments.length,x0) }),
      _432: (x0,x1) => x0.contains(x1),
      _433: (x0,x1) => x0.add(x1),
      _434: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._434(f,arguments.length,x0) }),
      _435: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._435(f,arguments.length,x0) }),
      _436: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._436(f,arguments.length,x0) }),
      _437: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._437(f,arguments.length,x0) }),
      _438: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._438(f,arguments.length,x0) }),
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
      _450: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._450(f,arguments.length,x0) }),
      _451: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._451(f,arguments.length,x0) }),
      _452: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._452(f,arguments.length,x0) }),
      _453: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._453(f,arguments.length,x0) }),
      _454: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._454(f,arguments.length,x0) }),
      _455: (x0,x1) => x0.remove(x1),
      _456: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._456(f,arguments.length,x0) }),
      _457: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._457(f,arguments.length,x0) }),
      _458: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._458(f,arguments.length,x0) }),
      _459: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._459(f,arguments.length,x0) }),
      _460: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._460(f,arguments.length,x0) }),
      _461: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._461(f,arguments.length,x0) }),
      _462: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._462(f,arguments.length,x0) }),
      _463: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._463(f,arguments.length,x0) }),
      _464: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._464(f,arguments.length,x0) }),
      _465: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._465(f,arguments.length,x0) }),
      _466: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._466(f,arguments.length,x0) }),
      _467: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._467(f,arguments.length,x0) }),
      _468: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._468(f,arguments.length,x0) }),
      _469: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._469(f,arguments.length,x0) }),
      _470: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._470(f,arguments.length,x0) }),
      _471: x0 => x0.focus(),
      _472: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      _473: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._473(f,arguments.length,x0) }),
      _474: (x0,x1) => x0.querySelectorAll(x1),
      _475: (x0,x1) => x0.hasAttribute(x1),
      _476: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._476(f,arguments.length,x0) }),
      _477: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._477(f,arguments.length,x0) }),
      _478: (x0,x1,x2,x3) => x0.execCommand(x1,x2,x3),
      _479: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._479(f,arguments.length,x0) }),
      _480: (x0,x1) => x0.createTextNode(x1),
      _481: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._481(f,arguments.length,x0) }),
      _482: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._482(f,arguments.length,x0) }),
      _483: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._483(f,arguments.length,x0) }),
      _484: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._484(f,arguments.length,x0) }),
      _485: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._485(f,arguments.length,x0) }),
      _486: (x0,x1,x2) => x0.scale(x1,x2),
      _487: (x0,x1) => x0.getComputedStyle(x1),
      _488: (x0,x1) => x0.getPropertyValue(x1),
      _489: x0 => x0.play(),
      _490: x0 => x0.pause(),
      _491: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._491(f,arguments.length,x0) }),
      _492: x0 => x0.getBoundingClientRect(),
      _493: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._493(f,arguments.length,x0) }),
      _494: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._494(f,arguments.length,x0) }),
      _495: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._495(f,arguments.length,x0) }),
      _496: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._496(f,arguments.length,x0) }),
      _497: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._497(f,arguments.length,x0) }),
      _498: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._498(f,arguments.length,x0) }),
      _499: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._499(f,arguments.length,x0) }),
      _500: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._500(f,arguments.length,x0) }),
      _501: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      _502: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._502(f,arguments.length,x0) }),
      _503: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._503(f,arguments.length,x0) }),
      _504: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._504(f,arguments.length,x0) }),
      _505: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._505(f,arguments.length,x0) }),
      _506: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._506(f,arguments.length,x0) }),
      _507: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._507(f,arguments.length,x0) }),
      _508: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._508(f,arguments.length,x0) }),
      _509: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._509(f,arguments.length,x0) }),
      _510: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._510(f,arguments.length,x0) }),
      _511: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._511(f,arguments.length,x0) }),
      _512: (x0,x1) => x0.removeProperty(x1),
      _513: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._513(f,arguments.length,x0) }),
      _514: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._514(f,arguments.length,x0) }),
      _515: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._515(f,arguments.length,x0) }),
      _516: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._516(f,arguments.length,x0) }),
      _517: x0 => x0.scrollIntoView(),
      _518: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._518(f,arguments.length,x0) }),
      _519: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._519(f,arguments.length,x0) }),
      _520: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._520(f,arguments.length,x0) }),
      _521: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._521(f,arguments.length,x0) }),
      _522: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._522(f,arguments.length,x0) }),
      _523: x0 => ({once: x0}),
      _524: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._524(f,arguments.length,x0) }),
      _525: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._525(f,arguments.length,x0) }),
      _526: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._526(f,arguments.length,x0) }),
      _527: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._527(f,arguments.length,x0) }),
      _528: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._528(f,arguments.length,x0) }),
      _529: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._529(f,arguments.length,x0) }),
      _530: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._530(f,arguments.length,x0) }),
      _536: (x0,x1,x2) => x0.setItem(x1,x2),
      _537: (x0,x1) => x0.getItem(x1),
      _538: (x0,x1) => x0.removeItem(x1),
      _539: x0 => new CustomEvent(x0),
      _540: (x0,x1,x2) => x0.open(x1,x2),
      _541: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._541(f,arguments.length,x0) }),
      _542: (module,f) => finalizeWrapper(f, function(x0) { return module.exports._542(f,arguments.length,x0) }),
      _550: o => o instanceof Array,
      _560: a => a.length,
      _562: (a, i) => a[i],
      _565: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      _568: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      _569: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      _570: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      _571: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      _572: o => o instanceof Uint8ClampedArray,
      _573: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      _574: o => o instanceof Uint16Array,
      _575: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      _576: o => o instanceof Int16Array,
      _577: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      _578: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      _579: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      _580: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      _581: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      _584: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      _585: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      _586: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      _587: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      _588: (a, i) => a.push(i),
      _589: (t, s) => t.set(s),
      _591: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      _593: o => o.buffer,
      _594: o => o.byteOffset,
      _595: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      _596: (b, o) => new DataView(b, o),
      _597: (b, o, l) => new DataView(b, o, l),
      _598: Function.prototype.call.bind(DataView.prototype.getUint8),
      _599: Function.prototype.call.bind(DataView.prototype.setUint8),
      _600: Function.prototype.call.bind(DataView.prototype.getInt8),
      _601: Function.prototype.call.bind(DataView.prototype.setInt8),
      _602: Function.prototype.call.bind(DataView.prototype.getUint16),
      _603: Function.prototype.call.bind(DataView.prototype.setUint16),
      _604: Function.prototype.call.bind(DataView.prototype.getInt16),
      _605: Function.prototype.call.bind(DataView.prototype.setInt16),
      _606: Function.prototype.call.bind(DataView.prototype.getUint32),
      _607: Function.prototype.call.bind(DataView.prototype.setUint32),
      _608: Function.prototype.call.bind(DataView.prototype.getInt32),
      _609: Function.prototype.call.bind(DataView.prototype.setInt32),
      _614: Function.prototype.call.bind(DataView.prototype.getFloat32),
      _615: Function.prototype.call.bind(DataView.prototype.setFloat32),
      _616: Function.prototype.call.bind(DataView.prototype.getFloat64),
      _617: Function.prototype.call.bind(DataView.prototype.setFloat64),
      _618: Function.prototype.call.bind(Number.prototype.toString),
      _619: Function.prototype.call.bind(BigInt.prototype.toString),
      _620: Function.prototype.call.bind(Number.prototype.toString),
      _621: (d, digits) => d.toFixed(digits),
      _624: (d, precision) => d.toPrecision(precision),
      _659: (x0,x1) => { x0.onerror = x1 },
      _661: (x0,x1) => { x0.onload = x1 },
      _678: x0 => x0.status,
      _683: x0 => x0.responseText,
      _726: (x0,x1) => { x0.title = x1 },
      _747: (x0,x1) => { x0.innerText = x1 },
      _755: x0 => x0.offsetWidth,
      _756: x0 => x0.offsetHeight,
      _757: x0 => x0.style,
      _954: x0 => x0.dataset,
      _962: (x0,x1,x2) => { x0[x1] = x2 },
      _1010: x0 => x0.content,
      _1114: (x0,x1) => { x0.target = x1 },
      _1141: (x0,x1) => { x0.href = x1 },
      _1187: (x0,x1) => { x0.alt = x1 },
      _1189: (x0,x1) => { x0.src = x1 },
      _1213: (x0,x1) => { x0.loading = x1 },
      _1234: (x0,x1) => { x0.src = x1 },
      _1241: (x0,x1) => { x0.allow = x1 },
      _1363: (x0,x1) => { x0.src = x1 },
      _1371: (x0,x1) => { x0.preload = x1 },
      _1375: x0 => x0.currentTime,
      _1376: (x0,x1) => { x0.currentTime = x1 },
      _1377: x0 => x0.duration,
      _1378: x0 => x0.paused,
      _1393: (x0,x1) => { x0.controls = x1 },
      _1667: x0 => x0.elements,
      _1671: (x0,x1) => { x0.htmlFor = x1 },
      _1690: x0 => x0.checked,
      _1691: (x0,x1) => { x0.checked = x1 },
      _1719: (x0,x1) => { x0.min = x1 },
      _1724: x0 => x0.name,
      _1725: (x0,x1) => { x0.name = x1 },
      _1729: (x0,x1) => { x0.placeholder = x1 },
      _1733: (x0,x1) => { x0.required = x1 },
      _1739: (x0,x1) => { x0.step = x1 },
      _1740: x0 => x0.type,
      _1741: (x0,x1) => { x0.type = x1 },
      _1744: x0 => x0.value,
      _1745: (x0,x1) => { x0.value = x1 },
      _1756: x0 => x0.selectionStart,
      _1779: (x0,x1) => { x0.disabled = x1 },
      _1794: (x0,x1) => { x0.type = x1 },
      _1834: x0 => x0.value,
      _1878: x0 => x0.name,
      _1879: (x0,x1) => { x0.name = x1 },
      _1881: (x0,x1) => { x0.placeholder = x1 },
      _1885: (x0,x1) => { x0.required = x1 },
      _1887: (x0,x1) => { x0.rows = x1 },
      _1893: x0 => x0.value,
      _2016: x0 => x0.content,
      _2036: x0 => x0.width,
      _2037: (x0,x1) => { x0.width = x1 },
      _2038: x0 => x0.height,
      _2039: (x0,x1) => { x0.height = x1 },
      _2093: (x0,x1) => { x0.strokeStyle = x1 },
      _2095: (x0,x1) => { x0.fillStyle = x1 },
      _2107: (x0,x1) => { x0.lineWidth = x1 },
      _2109: (x0,x1) => { x0.lineCap = x1 },
      _2447: () => globalThis.window,
      _2483: x0 => x0.document,
      _2486: x0 => x0.location,
      _2487: x0 => x0.history,
      _2521: x0 => x0.devicePixelRatio,
      _2769: x0 => x0.localStorage,
      _2777: x0 => x0.href,
      _2778: (x0,x1) => { x0.href = x1 },
      _2784: x0 => x0.hostname,
      _2788: x0 => x0.pathname,
      _2792: x0 => x0.hash,
      _2944: x0 => x0.data,
      _2991: (x0,x1) => { x0.onmessage = x1 },
      _3316: x0 => x0.readyState,
      _3325: x0 => x0.protocol,
      _3329: (x0,x1) => { x0.binaryType = x1 },
      _3332: x0 => x0.code,
      _3333: x0 => x0.reason,
      _5001: x0 => x0.target,
      _5050: x0 => x0.length,
      _5052: x0 => x0.length,
      _5088: x0 => x0.nodeType,
      _5091: x0 => x0.isConnected,
      _5093: x0 => x0.parentNode,
      _5095: x0 => x0.childNodes,
      _5096: x0 => x0.firstChild,
      _5103: (x0,x1) => { x0.textContent = x1 },
      _5107: () => globalThis.document,
      _5164: x0 => x0.documentElement,
      _5176: x0 => x0.referrer,
      _5180: x0 => x0.readyState,
      _5182: (x0,x1) => { x0.title = x1 },
      _5185: x0 => x0.body,
      _5187: x0 => x0.head,
      _5512: x0 => x0.tagName,
      _5514: (x0,x1) => { x0.id = x1 },
      _5516: (x0,x1) => { x0.className = x1 },
      _5517: x0 => x0.classList,
      _5531: x0 => x0.clientWidth,
      _5532: x0 => x0.clientHeight,
      _5537: x0 => x0.innerHTML,
      _5538: (x0,x1) => { x0.innerHTML = x1 },
      _5541: x0 => x0.children,
      _5543: x0 => x0.lastElementChild,
      _5844: x0 => x0.clientX,
      _5943: x0 => x0.key,
      _9592: (x0,x1) => { x0.alignItems = x1 },
      _9638: (x0,x1) => { x0.backfaceVisibility = x1 },
      _9640: (x0,x1) => { x0.background = x1 },
      _9648: (x0,x1) => { x0.backgroundColor = x1 },
      _9650: (x0,x1) => { x0.backgroundImage = x1 },
      _9654: (x0,x1) => { x0.backgroundPosition = x1 },
      _9666: (x0,x1) => { x0.backgroundSize = x1 },
      _9694: (x0,x1) => { x0.border = x1 },
      _9724: (x0,x1) => { x0.borderBottom = x1 },
      _9810: (x0,x1) => { x0.borderRadius = x1 },
      _9846: (x0,x1) => { x0.bottom = x1 },
      _9850: (x0,x1) => { x0.boxShadow = x1 },
      _9862: (x0,x1) => { x0.boxSizing = x1 },
      _9890: (x0,x1) => { x0.color = x1 },
      _9962: (x0,x1) => { x0.cursor = x1 },
      _9972: (x0,x1) => { x0.display = x1 },
      _10004: (x0,x1) => { x0.flex = x1 },
      _10008: (x0,x1) => { x0.flexDirection = x1 },
      _10012: (x0,x1) => { x0.flexGrow = x1 },
      _10016: (x0,x1) => { x0.flexWrap = x1 },
      _10036: (x0,x1) => { x0.fontFamily = x1 },
      _10048: (x0,x1) => { x0.fontSize = x1 },
      _10084: (x0,x1) => { x0.fontWeight = x1 },
      _10094: (x0,x1) => { x0.gap = x1 },
      _10130: (x0,x1) => { x0.gridTemplateColumns = x1 },
      _10135: x0 => x0.height,
      _10136: (x0,x1) => { x0.height = x1 },
      _10168: (x0,x1) => { x0.inset = x1 },
      _10186: (x0,x1) => { x0.justifyContent = x1 },
      _10192: (x0,x1) => { x0.left = x1 },
      _10194: (x0,x1) => { x0.letterSpacing = x1 },
      _10204: (x0,x1) => { x0.lineHeight = x1 },
      _10214: (x0,x1) => { x0.listStyle = x1 },
      _10222: (x0,x1) => { x0.margin = x1 },
      _10230: (x0,x1) => { x0.marginBottom = x1 },
      _10240: (x0,x1) => { x0.marginLeft = x1 },
      _10242: (x0,x1) => { x0.marginRight = x1 },
      _10244: (x0,x1) => { x0.marginTop = x1 },
      _10308: (x0,x1) => { x0.maxWidth = x1 },
      _10312: (x0,x1) => { x0.minHeight = x1 },
      _10318: (x0,x1) => { x0.minWidth = x1 },
      _10330: (x0,x1) => { x0.objectFit = x1 },
      _10364: (x0,x1) => { x0.overflow = x1 },
      _10412: (x0,x1) => { x0.padding = x1 },
      _10420: (x0,x1) => { x0.paddingBottom = x1 },
      _10432: (x0,x1) => { x0.paddingTop = x1 },
      _10450: (x0,x1) => { x0.perspective = x1 },
      _10452: (x0,x1) => { x0.perspectiveOrigin = x1 },
      _10460: (x0,x1) => { x0.pointerEvents = x1 },
      _10462: (x0,x1) => { x0.position = x1 },
      _10492: (x0,x1) => { x0.right = x1 },
      _10672: (x0,x1) => { x0.textAlign = x1 },
      _10688: (x0,x1) => { x0.textDecoration = x1 },
      _10754: (x0,x1) => { x0.top = x1 },
      _10758: (x0,x1) => { x0.transform = x1 },
      _10762: (x0,x1) => { x0.transformOrigin = x1 },
      _10764: (x0,x1) => { x0.transformStyle = x1 },
      _10766: (x0,x1) => { x0.transition = x1 },
      _10782: (x0,x1) => { x0.userSelect = x1 },
      _10826: (x0,x1) => { x0.width = x1 },
      _10854: (x0,x1) => { x0.zIndex = x1 },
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
