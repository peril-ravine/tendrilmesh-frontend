library tendrilmesh_shared.presentation.sections.comments;

import 'dart:js_interop';
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../date_format.dart';

// package:web types erase to JSObject on dart2wasm — `as` after isA()
// is a required retype, not a redundant cast.
// ignore_for_file: unnecessary_cast

/// Comments section for dynamic content pages (blog posts, projects, ...).
///
/// Reads the target from `content.dynamic` (`{collection, slug}`) which the
/// frontend injects on pattern-routed pages, falling back to the last URL
/// segment and a configured `collection`/`slug` in content.
///
/// Lists approved comments from `GET /api/comments` and posts new ones to
/// `POST /api/comments` (they enter the moderation queue).
Element renderCommentsSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'comments-section tendrilmesh-widget-content';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final dynamicInfo = content['dynamic'] is Map
      ? (content['dynamic'] as Map).cast<String, dynamic>()
      : const <String, dynamic>{};

  var collection = (dynamicInfo['collection'] ?? content['collection'])
          ?.toString() ??
      '';
  var slug = (dynamicInfo['slug'] ?? dynamicInfo['value'] ?? content['slug'])
          ?.toString() ??
      '';
  if (slug.isEmpty) {
    // Fall back to the last path segment (detail pages).
    final segments = window.location.pathname
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    slug = segments.isNotEmpty ? segments.last : '';
  }
  if (collection.isEmpty) {
    // Derive from the first path segment on pattern pages.
    final segments = window.location.pathname
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    if (segments.isNotEmpty) collection = segments.first;
  }
  if (collection.isEmpty || slug.isEmpty) {
    return container;
  }

  final heading = document.createElement('h3');
  heading.className = 'comments-title';
  heading.textContent = content['title'] as String? ?? 'Comments';
  container.appendChild(heading);

  final listEl = document.createElement('div');
  listEl.className = 'comments-list';
  container.appendChild(listEl);

  final emptyEl = document.createElement('p');
  emptyEl.className = 'comments-empty';
  emptyEl.textContent =
      content['emptyText'] as String? ?? 'No comments yet — be the first.';
  listEl.appendChild(emptyEl);

  // --- Submit form ---
  final form = document.createElement('form') as HTMLFormElement;
  form.className = 'comments-form';

  void addInput(String name, String label, String type,
      {bool required = false, String placeholder = ''}) {
    final wrap = document.createElement('div');
    wrap.className = 'contact-field';
    final input = document.createElement('input') as HTMLInputElement
      ..name = name
      ..type = type
      ..required = required
      ..placeholder = placeholder
      ..className = 'contact-input';
    final labelEl = document.createElement('label') as HTMLLabelElement
      ..className = 'contact-label'
      ..textContent = label
      ..htmlFor = 'comment-$name';
    input.id = 'comment-$name';
    wrap.append(labelEl);
    wrap.append(input);
    form.appendChild(wrap);
  }

  addInput('author_name', 'Name', 'text',
      required: true, placeholder: 'Your name');
  addInput('author_email', 'Email', 'email', placeholder: 'you@example.com');

  final bodyWrap = document.createElement('div');
  bodyWrap.className = 'contact-field';
  final bodyInput = document.createElement('textarea') as HTMLTextAreaElement
    ..name = 'body'
    ..required = true
    ..placeholder = 'Write a comment'
    ..className = 'contact-input'
    ..id = 'comment-body';
  final bodyLabel = document.createElement('label') as HTMLLabelElement
    ..className = 'contact-label'
    ..textContent = 'Comment'
    ..htmlFor = 'comment-body';
  bodyWrap.append(bodyLabel);
  bodyWrap.append(bodyInput);
  form.appendChild(bodyWrap);

  final status = document.createElement('p') as HTMLElement
    ..className = 'comments-form-status'
    ..style.display = 'none';

  final submit = document.createElement('button') as HTMLButtonElement
    ..type = 'submit'
    ..className = 'contact-submit newsletter-submit'
    ..textContent = content['submitText'] as String? ?? 'Post comment';

  form.append(submit);
  form.append(status);
  container.appendChild(form);

  void loadComments() {
    final apiUrl =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiUrl == null) return;
    final client = ApiClient(baseUrl: apiUrl.content);
    client
        .getJson(
            '/comments?collection=${Uri.encodeQueryComponent(collection)}&slug=${Uri.encodeQueryComponent(slug)}')
        .then((data) {
      final comments = data['data'] as List? ?? const [];
      listEl.textContent = '';
      if (comments.isEmpty) {
        listEl.appendChild(emptyEl);
        return;
      }
      for (final c in comments) {
        if (c is! Map) continue;
        final item = document.createElement('div') as HTMLDivElement
          ..className = 'comment-item';
        final head = document.createElement('div') as HTMLDivElement
          ..className = 'comment-head';
        final author = document.createElement('strong') as HTMLElement
          ..textContent = (c['author_name'] ?? 'Anonymous').toString();
        final date = document.createElement('span') as HTMLSpanElement
          ..className = 'comment-date'
          ..textContent = formatApiDate(c['created_at']?.toString());
        head.append(author);
        head.append(date);
        final body = document.createElement('p') as HTMLParagraphElement
          ..className = 'comment-body'
          ..textContent = (c['body'] ?? '').toString();
        item.append(head);
        item.append(body);
        listEl.appendChild(item);
      }
    }).catchError((e) {
      TendrilMeshLogger.debug('Comments load failed: $e');
      final note = document.createElement('p') as HTMLParagraphElement
        ..className = 'comments-empty'
        ..textContent = 'Comments unavailable — please try again later.';
      listEl.appendChild(note);
    });
  }

  loadComments();

  form.onSubmit.listen((event) async {
    event.preventDefault();
    submit.disabled = true;
    status.style.display = 'none';

    final data = <String, dynamic>{
      'collection': collection,
      'slug': slug,
    };
    final elements = form.elements;
    for (var i = 0; i < elements.length; i++) {
      final el = elements.item(i);
      if (el.isA<HTMLInputElement>() &&
          (el as HTMLInputElement).name.isNotEmpty) {
        data[(el as HTMLInputElement).name] =
            (el as HTMLInputElement).value;
      } else if (el.isA<HTMLTextAreaElement>() &&
          (el as HTMLTextAreaElement).name.isNotEmpty) {
        data[(el as HTMLTextAreaElement).name] =
            (el as HTMLTextAreaElement).value;
      }
    }

    try {
      final apiUrl =
          document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
      final client = ApiClient(baseUrl: apiUrl.content);
      await client.post('/comments', body: data);

      status.textContent =
          content['pendingText'] as String? ??
              'Thanks! Your comment is awaiting moderation.';
      status.className = 'comments-form-status comments-form-ok';
      status.style.display = 'block';
      form.reset();
    } catch (e) {
      status.textContent = apiErrorMessage(e);
      status.className = 'comments-form-status comments-form-error';
      status.style.display = 'block';
      TendrilMeshLogger.error('Comment submit failed', e);
    } finally {
      submit.disabled = false;
    }
  });

  return container;
}
