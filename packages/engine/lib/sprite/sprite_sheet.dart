import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Sprite sheet: one PNG/WebP atlas + JSON frame map.
/// Frame map format (per Village-Asset-Pipeline.md contract):
///   {"frames": {"name": {"x":0,"y":0,"w":32,"h":48}, ...},
///    "animations": {"walk": ["f0","f1",...], ...}}
class SpriteSheet {
  SpriteSheet._(this.image, this.frames, this.animations);

  final JSAny image; // ImageBitmap or HTMLCanvasElement
  final Map<String, SpriteFrame> frames;
  final Map<String, List<String>> animations;

  SpriteFrame? frame(String name) => frames[name];
  List<String>? animation(String name) => animations[name];

  /// Parse the JSON side of a sheet (image loaded separately).
  factory SpriteSheet.fromMeta(JSAny image, String metaJson) {
    final doc = jsonDecode(metaJson) as Map<String, dynamic>;
    final raw = doc['frames'] as Map<String, dynamic>? ?? {};
    final frames = <String, SpriteFrame>{};
    raw.forEach((name, f) {
      final m = f as Map<String, dynamic>;
      frames[name] = SpriteFrame(
          (m['x'] as num).toInt(),
          (m['y'] as num).toInt(),
          (m['w'] as num).toInt(),
          (m['h'] as num).toInt());
    });
    final anims = <String, List<String>>{};
    (doc['animations'] as Map<String, dynamic>? ?? {})
        .forEach((name, list) {
      anims[name] = (list as List).map((e) => e.toString()).toList();
    });
    return SpriteSheet._(image, frames, anims);
  }

  /// Load image + meta in one shot. [metaUrl] is the .json path;
  /// the image URL is derived by swapping the extension for .png.
  static Future<SpriteSheet?> load(String metaUrl) async {
    try {
      final metaRes = await web.window.fetch(metaUrl.toJS).toDart;
      if (metaRes.ok != true) return null;
      final metaText = (await metaRes.text().toDart).toDart;
      final doc = jsonDecode(metaText) as Map<String, dynamic>;
      final imgUrl = (doc['image'] as String?) ??
          metaUrl.replaceAll(RegExp(r'\.json$'), '.png');
      final imgRes = await web.window.fetch(imgUrl.toJS).toDart;
      if (imgRes.ok != true) return null;
      final blob = await imgRes.blob().toDart;
      final bmp = await web.window.createImageBitmap(blob).toDart;
      return SpriteSheet.fromMeta(bmp, metaText);
    } catch (_) {
      return null;
    }
  }
}

class SpriteFrame {
  const SpriteFrame(this.x, this.y, this.w, this.h);
  final int x, y, w, h;
}
