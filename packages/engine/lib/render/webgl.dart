import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;
import '../core/math.dart';

/// Minimal WebGL2 renderer: textured quads with MVP transforms.
/// Enough for the E.1 proof; scene-graph batching lands in E.2.
class WebGlRenderer {
  WebGlRenderer(this.canvas);

  final web.HTMLCanvasElement canvas;
  late final web.WebGL2RenderingContext gl;

  web.WebGLProgram? _prog;
  web.WebGLUniformLocation? _mvpLoc, _texLoc, _colorLoc;
  web.WebGLBuffer? _quadBuf;
  bool _ready = false;

  static const _vs = '''
#version 300 es
layout(location=0) in vec2 aPos;
layout(location=1) in vec2 aUV;
uniform mat4 uMVP;
out vec2 vUV;
void main(){ vUV=aUV; gl_Position=uMVP*vec4(aPos,0.,1.); }
''';

  static const _fs = '''
#version 300 es
precision mediump float;
in vec2 vUV;
uniform sampler2D uTex;
uniform vec4 uColor;
out vec4 frag;
void main(){ frag=texture(uTex,vUV)*uColor; }
''';

  bool init() {
    final ctx = canvas.getContext('webgl2');
    if (ctx is! web.WebGL2RenderingContext) {
      web.console.error('engine: WebGL2 unavailable on this canvas'.toJS);
      return false;
    }
    gl = ctx;
    gl.enable(web.WebGL2RenderingContext.DEPTH_TEST);
    gl.enable(web.WebGL2RenderingContext.BLEND);
    gl.blendFunc(
        web.WebGL2RenderingContext.SRC_ALPHA,
        web.WebGL2RenderingContext.ONE_MINUS_SRC_ALPHA);
    _prog = _program(_vs, _fs);
    if (_prog == null) return false;
    _mvpLoc = gl.getUniformLocation(_prog!, 'uMVP');
    _texLoc = gl.getUniformLocation(_prog!, 'uTex');
    _colorLoc = gl.getUniformLocation(_prog!, 'uColor');
    // Interleaved pos(2)+uv(2) quad, two triangles.
    final data = Float32List.fromList([
      -0.5, -0.5, 0, 0, //
      0.5, -0.5, 1, 0, //
      0.5, 0.5, 1, 1, //
      -0.5, -0.5, 0, 0, //
      0.5, 0.5, 1, 1, //
      -0.5, 0.5, 0, 1,
    ]);
    _quadBuf = gl.createBuffer();
    gl.bindBuffer(web.WebGL2RenderingContext.ARRAY_BUFFER, _quadBuf);
    gl.bufferData(web.WebGL2RenderingContext.ARRAY_BUFFER, data.toJS,
        web.WebGL2RenderingContext.STATIC_DRAW);
    _ready = true;
    return true;
  }

  void resize(int w, int h) {
    if (canvas.width != w) canvas.width = w;
    if (canvas.height != h) canvas.height = h;
  }

  void clear(double r, double g, double b) {
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.clearColor(r, g, b, 1);
    gl.clear(web.WebGL2RenderingContext.COLOR_BUFFER_BIT |
        web.WebGL2RenderingContext.DEPTH_BUFFER_BIT);
  }

  /// Upload a decoded image (ImageBitmap/canvas) as a texture.
  web.WebGLTexture uploadTexture(JSAny image) {
    final tex = gl.createTexture()!;
    gl.bindTexture(web.WebGL2RenderingContext.TEXTURE_2D, tex);
    gl.texImage2D(
        web.WebGL2RenderingContext.TEXTURE_2D,
        0,
        web.WebGL2RenderingContext.RGBA,
        web.WebGL2RenderingContext.RGBA.toJS,
        web.WebGL2RenderingContext.UNSIGNED_BYTE.toJS,
        image);
    for (final p in [
      (web.WebGL2RenderingContext.TEXTURE_MIN_FILTER,
          web.WebGL2RenderingContext.LINEAR),
      (web.WebGL2RenderingContext.TEXTURE_MAG_FILTER,
          web.WebGL2RenderingContext.LINEAR),
      (web.WebGL2RenderingContext.TEXTURE_WRAP_S,
          web.WebGL2RenderingContext.CLAMP_TO_EDGE),
      (web.WebGL2RenderingContext.TEXTURE_WRAP_T,
          web.WebGL2RenderingContext.CLAMP_TO_EDGE),
    ]) {
      gl.texParameteri(web.WebGL2RenderingContext.TEXTURE_2D, p.$1, p.$2);
    }
    return tex;
  }

  /// Draw one textured quad: unit quad scaled/translated by [model]
  /// (TRS), [mvp] = camera viewProjection. [u] selects texture unit 0.
  void drawQuad(
      Float64List16 model,
      Float64List16 mvp,
      web.WebGLTexture tex,
      [double r = 1, double g = 1, double b = 1, double a = 1]) {
    if (!_ready) return;
    final prod = Mat4.multiply(mvp, model);
    final mvpData = Float32List(16);
    for (var i = 0; i < 16; i++) {
      mvpData[i] = prod[i];
    }
    gl.useProgram(_prog);
    if (_mvpLoc != null) {
      gl.uniformMatrix4fv(_mvpLoc, false, mvpData.toJS);
    }
    gl.activeTexture(web.WebGL2RenderingContext.TEXTURE0);
    gl.bindTexture(web.WebGL2RenderingContext.TEXTURE_2D, tex);
    if (_texLoc != null) gl.uniform1i(_texLoc, 0);
    if (_colorLoc != null) {
      gl.uniform4f(_colorLoc, r, g, b, a);
    }
    gl.bindBuffer(web.WebGL2RenderingContext.ARRAY_BUFFER, _quadBuf);
    const stride = 16; // 4 floats * 4 bytes
    gl.enableVertexAttribArray(0);
    gl.vertexAttribPointer(0, 2, web.WebGL2RenderingContext.FLOAT, false,
        stride, 0);
    gl.enableVertexAttribArray(1);
    gl.vertexAttribPointer(1, 2, web.WebGL2RenderingContext.FLOAT, false,
        stride, 8);
    gl.drawArrays(web.WebGL2RenderingContext.TRIANGLES, 0, 6);
  }

  web.WebGLProgram? _program(String vs, String fs) {
    final v = _shader(web.WebGL2RenderingContext.VERTEX_SHADER, vs);
    final f = _shader(web.WebGL2RenderingContext.FRAGMENT_SHADER, fs);
    if (v == null || f == null) return null;
    final p = gl.createProgram()!;
    gl.attachShader(p, v);
    gl.attachShader(p, f);
    gl.linkProgram(p);
    if (gl.getProgramParameter(
            p, web.WebGL2RenderingContext.LINK_STATUS) !=
        true) {
      web.console
          .error('engine shader link: ${gl.getProgramInfoLog(p)}'.toJS);
      return null;
    }
    return p;
  }

  web.WebGLShader? _shader(int type, String src) {
    final s = gl.createShader(type)!;
    gl.shaderSource(s, src);
    gl.compileShader(s);
    if (gl.getShaderParameter(
            s, web.WebGL2RenderingContext.COMPILE_STATUS) !=
        true) {
      web.console
          .error('engine shader compile: ${gl.getShaderInfoLog(s)}'.toJS);
      return null;
    }
    return s;
  }

  bool get ready => _ready;
}
