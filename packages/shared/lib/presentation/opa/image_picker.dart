library tendrilmesh_shared.presentation.opa.image_picker;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../application/services/service_locator.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'ui_kit.dart';

/// Reusable media picker for OPA content modals — port of PerilRavine's
/// ImagePicker: one modal offering BOTH upload (multipart to
/// `/assets/user`) and selection from the user's media library
/// (`GET /assets/user?asset_type=…`). [assetType] scopes the library and
/// upload accept-list: 'image' (default), 'video', 'audio', 'file', or
/// '' for the whole library.
///
/// The picker renders into its own body-level host so it stacks above an
/// open [OpaModal] (which owns `.opa-modal-backdrop` cleanup).
///
/// Wire once per modal via [wire] — any `[data-action="pick-image"]` /
/// `[data-action="clear-image"]` button with a `data-field` attribute
/// targeting an input inside `.opa-image-picker` is handled by delegation.
class OpaImagePicker {
  OpaImagePicker._();

  static const String _hostId = 'opa-image-picker-host';

  static List<Map<String, dynamic>> _assets = [];
  static List<String> _pinned = [];
  static bool _loading = false;
  static String _status = '';
  static String _assetType = 'image';
  static void Function(String imageUrl)? _onSelect;
  static bool _hostWired = false;

  static ApiClient get _api => locator.get<ApiClient>();

  /// Open the picker. [onSelect] receives the chosen image URL/path.
  /// [pinned] URLs are shown first in the grid — e.g. media attached
  /// to the article currently being laid out.
  static Future<void> open({
    required void Function(String imageUrl) onSelect,
    String assetType = 'image',
    List<String> pinned = const [],
  }) async {
    _onSelect = onSelect;
    _assetType = assetType;
    _pinned = pinned;
    _status = '';
    _hostWired = false;
    _ensureHost();
    _render();
    await _loadAssets();
    _render();
  }

  static void close() {
    web.document.getElementById(_hostId)?.remove();
  }

  /// Delegate pick/clear actions inside [root] (typically a modal host).
  /// Also validates URL text input inside `.opa-image-picker` fields:
  /// only web URLs (`https?://`, site-relative `/`, `data:image/`) are
  /// accepted — anything else is flagged invalid.
  static void wire(web.Element root) {
    root.addEventListener(
      'click',
      ((web.Event event) {
        final target = event.target as web.Element?;
        final btn =
            target?.closest('[data-action="pick-image"], [data-action="clear-image"]');
        if (btn == null) return;
        event.preventDefault();
        final field = btn.getAttribute('data-field') ?? '';
        if (field.isEmpty) return;
        if (btn.getAttribute('data-action') == 'clear-image') {
          _applyField(btn, '');
          return;
        }
        open(
          onSelect: (url) => _applyField(btn, url),
          assetType: btn.getAttribute('data-asset-type') ?? 'image',
        );
      }).toJS,
    );

    root.addEventListener(
      'input',
      ((web.Event event) {
        final t = event.target as web.Element?;
        if (t == null || t.tagName != 'INPUT') return;
        final picker = t.closest('.opa-image-picker');
        if (picker == null) return;
        final value = (t as web.HTMLInputElement).value;
        final ok = value.isEmpty || _isWebUrl(value);
        t.classList.toggle('opa-input--invalid', !ok);
        final hint = picker.querySelector('.opa-image-url-hint');
        if (hint != null) {
          hint.classList.toggle('opa-image-url-hint--invalid', !ok);
        }
      }).toJS,
    );
  }

  /// Allowed manual-entry values: web URLs and site-relative paths.
  static bool _isWebUrl(String v) {
    return v.startsWith('https://') ||
        v.startsWith('http://') ||
        v.startsWith('/') ||
        v.startsWith('data:image/');
  }

  /// Write the chosen URL into the field input + preview inside the same
  /// `.opa-image-picker` container as [anchor].
  static void _applyField(web.Element anchor, String url) {
    final picker = anchor.closest('.opa-image-picker');
    if (picker == null) return;
    final field = anchor.getAttribute('data-field') ?? '';
    final input = picker.querySelector('input[name="$field"]');
    if (input != null) {
      (input as web.HTMLInputElement).value = url;
      input.classList.remove('opa-input--invalid');
    }
    final preview = picker.querySelector('.opa-image-preview');
    if (preview != null) {
      final img = preview as web.HTMLImageElement;
      if (url.isEmpty) {
        (preview as web.HTMLElement).style.display = 'none';
        img.removeAttribute('src');
      } else {
        img.src = url;
        (preview as web.HTMLElement).style.display = '';
      }
    }
    final attached = picker.querySelector('.opa-media-attached');
    if (attached != null) {
      final el = attached as web.HTMLElement;
      el.textContent = url.isEmpty ? '' : '📎 ${url.split('/').last}';
      el.style.display = url.isEmpty ? 'none' : 'inline';
    }
    final hint = picker.querySelector('.opa-image-url-hint');
    if (hint != null) hint.classList.remove('opa-image-url-hint--invalid');
  }

  static web.Element _ensureHost() {
    var host = web.document.getElementById(_hostId);
    if (host == null) {
      host = web.document.createElement('div');
      host.id = _hostId;
      web.document.body?.append(host);
    }
    return host;
  }

  static Future<void> _loadAssets() async {
    _loading = true;
    try {
      final raw = await _api.getJsonList(
          _assetType.isEmpty ? '/assets/user' : '/assets/user?asset_type=$_assetType');
      final library = raw
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      // Pinned assets float to the top; library entries dedupe by URL.
      final pinnedUrls = _pinned.toSet();
      _assets = [
        for (final u in _pinned)
          {'url': u, 'name': u.split('/').last, 'asset_type': _assetType},
        ...library.where(
            (a) => !pinnedUrls.contains('${a['url'] ?? ''}')),
      ];
    } catch (e) {
      TendrilMeshLogger.warn('Image picker: failed to load media library: $e');
      _assets = [];
      _status = 'Could not load your media library — you can still upload.';
    } finally {
      _loading = false;
    }
  }

  static void _render() {
    final host = web.document.getElementById(_hostId);
    if (host == null) return;

    final noun = _assetType.isEmpty ? 'media' : _assetType;
    final grid = _loading
        ? '<p class="opa-picker-status">Loading $noun…</p>'
        : _assets.isEmpty
            ? '<p class="opa-picker-status">No uploaded $noun yet — upload one above.</p>'
            : '<div class="opa-picker-grid">${_assets.map(_tile).join()}</div>';

    host.innerHTML = '''
      <div class="opa-picker-backdrop">
        <div class="opa-picker" role="dialog" aria-modal="true">
          <div class="opa-picker-header">
            <h3>Choose ${_assetType.isEmpty ? 'media' : _assetType}</h3>
            <button type="button" class="opa-modal-close" data-ip="close" aria-label="Close">×</button>
          </div>
          <div class="opa-picker-upload">
            <input type="file" id="opa-ip-file" accept="${_acceptAttr(_assetType)}" class="opa-input">
            <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-ip="upload">Upload</button>
            <span class="opa-picker-status">${OpaDom.esc(_status)}</span>
          </div>
          $grid
        </div>
      </div>'''.toJS;

    _wire(host);
  }

  static String _tile(Map<String, dynamic> a) {
    final url = '${a['url'] ?? ''}';
    final name = '${a['name'] ?? 'file'}';
    final type = '${a['asset_type'] ?? _assetTypeOf(url)}';
    final inner = type == 'image' || url.isEmpty
        ? (url.isEmpty
            ? '<div class="opa-picker-tile-empty"></div>'
            : '<img src="${OpaDom.esc(url)}" alt="${OpaDom.esc(name)}" loading="lazy">')
        : '<div class="opa-picker-tile-file"><span class="opa-picker-tile-type">${OpaDom.esc(type.toUpperCase())}</span><span class="opa-picker-tile-name">${OpaDom.esc(name)}</span></div>';
    return '<button type="button" class="opa-picker-tile" data-ip="pick" '
        'data-url="${OpaDom.esc(url)}" title="${OpaDom.esc(name)}">$inner</button>';
  }

  /// Best-effort asset type from a URL extension (library rows carry
  /// asset_type; this is a fallback for older entries).
  static String _assetTypeOf(String url) {
    final ext = url.split('.').last.toLowerCase();
    return switch (ext) {
      'jpg' || 'jpeg' || 'png' || 'webp' || 'gif' || 'svg' => 'image',
      'mp4' || 'webm' || 'mov' => 'video',
      'mp3' || 'wav' || 'ogg' || 'm4a' || 'flac' => 'audio',
      _ => 'file',
    };
  }

  static String _acceptAttr(String type) => switch (type) {
        'image' =>
          'image/jpeg,image/png,image/webp,image/gif,image/svg+xml',
        'video' => 'video/mp4,video/webm,video/quicktime,.mov',
        'audio' =>
          'audio/mpeg,audio/mp3,audio/wav,audio/x-wav,audio/ogg,audio/mp4,audio/x-m4a,audio/flac,.mp3,.wav,.ogg,.m4a,.flac',
        'file' =>
          'image/jpeg,image/png,image/webp,image/gif,video/mp4,video/webm,audio/mpeg,audio/wav,audio/ogg,application/pdf',
        _ =>
          'image/jpeg,image/png,image/webp,image/gif,image/svg+xml,video/mp4,video/webm,video/quicktime,audio/mpeg,audio/wav,audio/ogg,audio/mp4,audio/flac,application/pdf',
      };

  static void _wire(web.Element host) {
    if (_hostWired) return;
    _hostWired = true;
    host.addEventListener(
      'click',
      ((web.Event event) {
        final target = event.target as web.Element?;
        final btn = target?.closest('[data-ip]');
        final backdrop = target != null &&
            target.classList.contains('opa-picker-backdrop');
        if (btn == null && !backdrop) return;
        final action = btn?.getAttribute('data-ip') ?? (backdrop ? 'close' : '');
        if (action == 'close') {
          close();
        } else if (action == 'pick') {
          final url = btn?.getAttribute('data-url') ?? '';
          final cb = _onSelect;
          close();
          if (url.isNotEmpty) cb?.call(url);
        } else if (action == 'upload') {
          unawaited(_handleUpload());
        }
      }).toJS,
    );
  }

  static Future<void> _handleUpload() async {
    final input = web.document.getElementById('opa-ip-file');
    // tagName check — `is web.HTMLInputElement` is unreliable under
    // dart2wasm (matches every DOM object).
    if (input == null || input.tagName != 'INPUT') return;
    final files = (input as web.HTMLInputElement).files;
    if (files == null || files.length == 0) {
      _status = 'Choose a file first.';
      _render();
      return;
    }
    final file = files.item(0);
    if (file == null) return;

    _status = 'Uploading…';
    _render();
    try {
      final endpoint = _assetType.isEmpty
          ? '/assets/user'
          : '/assets/user?asset_type=$_assetType';
      final raw = await _api.uploadFile(endpoint, file, 'file');
      final data = jsonDecode(raw);
      final url = data is Map ? '${data['url'] ?? ''}' : '';
      if (url.isNotEmpty) {
        final cb = _onSelect;
        close();
        cb?.call(url);
        return;
      }
      await _loadAssets();
      _status = 'Uploaded.';
      _render();
    } catch (e) {
      _status = 'Upload failed: $e';
      _render();
    }
  }
}
