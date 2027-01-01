/// The spelling of [requested] the engine will take, or null to let the model
/// decide.
///
/// The engine compares codes exactly and refuses the rest, one utterance at a
/// time, so this runs before a session starts instead. [supported] is what
/// the loaded model advertises. Case and `_` for `-` are forgiven, and a
/// region the model does not list falls back to its language: `en-US` finds
/// `en`. That is also the safer request where the engine would take both: one
/// model accepts `es-ES` but was only trained on `es`. The other way round,
/// `en` takes the first region listed, such as `en-US`.
///
/// Throws [ArgumentError] when the model does not have the language. A model
/// that advertises none cannot be checked, so the request goes through as is.
String? resolveLanguage(String? requested, List<String> supported) {
  if (requested == null) return null;
  final wanted = requested.trim().replaceAll('_', '-').toLowerCase();
  if (wanted == 'auto') return null;
  if (wanted.isEmpty) {
    throw ArgumentError.value(requested, 'language', 'must not be empty');
  }
  if (supported.isEmpty) return requested;

  String base(String code) => code.split('-').first;
  String? first(bool Function(String code) test) {
    for (final code in supported) {
      if (test(code.toLowerCase())) return code;
    }
    return null;
  }

  final match =
      first((code) => code == wanted) ??
      first((code) => code == base(wanted)) ??
      (wanted.contains('-') ? null : first((code) => base(code) == wanted));
  if (match != null) return match;
  throw ArgumentError.value(
    requested,
    'language',
    'not supported by this model, which has ${supported.join(', ')}',
  );
}
