library tendrilmesh_shared.widgets.office_form_spec;

/// Server-driven form specs (Workstream N).
///
/// Site-def `office.forms.<form_id>` declares field rules that the
/// shared validator enforces client-side before submit. Specs are
/// advisory — the server (`StudioApi` validators) stays authoritative.
/// Forms keep their own markup; they pass a values map and render the
/// returned errors.
///
/// ```json
/// "forms": { "ledger_entry": { "fields": [
///   { "name": "kind", "type": "select", "required": true,
///     "enum": ["income", "expense"] },
///   { "name": "amount", "type": "number", "min": 0.01,
///     "when": { "field": "kind", "in": ["income", "expense"] } }
/// ] } }
/// ```

/// One field's validation rules. All set rules apply (AND) when the
/// field's [when] clause passes (or is absent).
class OfficeFieldSpec {
  const OfficeFieldSpec({
    required this.name,
    this.type = 'text',
    this.label,
    this.required = false,
    this.min,
    this.max,
    this.minLength,
    this.maxLength,
    this.pattern,
    this.enumValues,
    this.when,
    this.message,
  });

  final String name;
  final String type; // text|number|date|select|textarea
  final String? label;
  final bool required;
  final num? min;
  final num? max;
  final int? minLength;
  final int? maxLength;
  final String? pattern;
  final List<String>? enumValues;

  /// Conditional activation — `{field, eq|in|neq}` against sibling
  /// values. Rules only apply when this passes.
  final Map<String, dynamic>? when;

  /// Custom error message override (used for the first failing rule).
  final String? message;

  factory OfficeFieldSpec.fromJson(Map<String, dynamic> m) {
    return OfficeFieldSpec(
      name: '${m['name'] ?? ''}',
      type: '${m['type'] ?? 'text'}',
      label: m['label']?.toString(),
      required: m['required'] == true,
      min: m['min'] is num ? m['min'] as num : null,
      max: m['max'] is num ? m['max'] as num : null,
      minLength: m['min_length'] is num
          ? (m['min_length'] as num).toInt()
          : null,
      maxLength: m['max_length'] is num
          ? (m['max_length'] as num).toInt()
          : null,
      pattern: m['pattern']?.toString(),
      enumValues: (m['enum'] as List?)?.map((e) => '$e').toList(),
      when: m['when'] is Map
          ? (m['when'] as Map).cast<String, dynamic>()
          : null,
      message: m['message']?.toString(),
    );
  }
}

/// A form's field specs.
class OfficeFormSpec {
  const OfficeFormSpec({this.fields = const []});

  final List<OfficeFieldSpec> fields;

  factory OfficeFormSpec.fromJson(Map<String, dynamic> m) {
    return OfficeFormSpec(
      fields: [
        for (final f in (m['fields'] as List? ?? const []))
          if (f is Map)
            OfficeFieldSpec.fromJson(f.cast<String, dynamic>()),
      ],
    );
  }
}

/// `when` clause: `{field: 'kind', in|eq|neq: …}` — same ops as the
/// manifest `record_where` matcher, evaluated against form values.
bool _whenPasses(Map<String, dynamic>? when, Map<String, dynamic> values) {
  if (when == null || when.isEmpty) return true;
  final field = '${when['field'] ?? ''}';
  final actual = values[field];
  if (when.containsKey('in')) {
    final list = when['in'];
    return list is List && list.any((v) => '$actual' == '$v');
  }
  if (when.containsKey('neq')) return '$actual' != '${when['neq']}';
  if (when.containsKey('eq')) return '$actual' == '${when['eq']}';
  // No recognized predicate → treat as always-true.
  return true;
}

String _fieldLabel(OfficeFieldSpec f) =>
    f.label ?? f.name.replaceAll('_', ' ');

/// Validate [values] against [spec]. Returns field-name → message for
/// each failing field (first error per field). Empty map = valid.
Map<String, String> officeFormValidate(
    OfficeFormSpec? spec, Map<String, dynamic> values) {
  final errors = <String, String>{};
  if (spec == null) return errors;
  for (final f in spec.fields) {
    if (f.name.isEmpty || errors.containsKey(f.name)) continue;
    if (!_whenPasses(f.when, values)) continue;

    final raw = values[f.name];
    final text = raw?.toString().trim() ?? '';
    final empty = text.isEmpty;

    if (f.required && empty) {
      errors[f.name] = '${_fieldLabel(f)} is required.';
      continue;
    }
    if (empty) continue; // optional + empty → skip remaining rules

    if (f.type == 'number') {
      final n = num.tryParse(text);
      if (n == null) {
        errors[f.name] = '${_fieldLabel(f)} must be a number.';
        continue;
      }
      if (f.min != null && n < f.min!) {
        errors[f.name] = f.message ??
            '${_fieldLabel(f)} must be at least ${f.min}.';
        continue;
      }
      if (f.max != null && n > f.max!) {
        errors[f.name] = f.message ??
            '${_fieldLabel(f)} must be at most ${f.max}.';
        continue;
      }
    }

    if (f.minLength != null && text.length < f.minLength!) {
      errors[f.name] = f.message ??
          '${_fieldLabel(f)} must be at least ${f.minLength} characters.';
      continue;
    }
    if (f.maxLength != null && text.length > f.maxLength!) {
      errors[f.name] = f.message ??
          '${_fieldLabel(f)} must be at most ${f.maxLength} characters.';
      continue;
    }
    if (f.enumValues != null &&
        f.enumValues!.isNotEmpty &&
        !f.enumValues!.contains(text)) {
      errors[f.name] = f.message ??
          '${_fieldLabel(f)} must be one of: ${f.enumValues!.join(', ')}.';
      continue;
    }
    if (f.pattern != null && f.pattern!.isNotEmpty) {
      try {
        if (!RegExp(f.pattern!).hasMatch(text)) {
          errors[f.name] = f.message ??
              '${_fieldLabel(f)} format is invalid.';
          continue;
        }
      } catch (_) {}
    }
  }
  return errors;
}

/// Merge a site-def form spec over a built-in default: fields with the
/// same `name` are replaced in place, new names append. Used so a
/// site-def can tighten one rule without redeclaring the form.
OfficeFormSpec mergeOfficeFormSpecs(OfficeFormSpec? base, OfficeFormSpec? over) {
  if (base == null) return over ?? const OfficeFormSpec();
  if (over == null) return base;
  final byName = {for (final f in base.fields) f.name: f};
  final order = [for (final f in base.fields) f.name];
  for (final f in over.fields) {
    if (!byName.containsKey(f.name)) order.add(f.name);
    byName[f.name] = f;
  }
  return OfficeFormSpec(fields: [for (final n in order) byName[n]!]);
}
