import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:transcribe_cpp/transcribe_cpp.dart';

/// A few good starting points, shown above the full catalogue.
const recommended = <({ModelId id, String title, String note})>[
  (
    id: ModelId('parakeet-tdt_ctc-110m-Q4_K_M'),
    title: 'Parakeet 110M',
    note: 'English. 2.5% word error rate on LibriSpeech.',
  ),
  (
    id: ModelId('moonshine-streaming-tiny-Q8_0'),
    title: 'Moonshine Streaming Tiny',
    note: 'English. About half the size of Parakeet.',
  ),
  (
    id: ModelId('whisper-base-Q4_K_M'),
    title: 'Whisper Base',
    note: '99 languages.',
  ),
];

/// One model, in every size the catalogue offers it.
class ModelGroup {
  ModelGroup(this.sizes);

  /// Smallest first.
  final List<ModelDescriptor> sizes;

  ModelDescriptor get first => sizes.first;
  String get name => first.displayName;
  String get variant => first.variant;

  /// The size to offer by default: Q4_K_M where there is one, which loses
  /// little accuracy for a much smaller file, otherwise the smallest.
  ModelDescriptor get suggested =>
      sizes.firstWhere((d) => d.quant == 'Q4_K_M', orElse: () => first);
}

/// The catalogue grouped by model, smallest model first.
List<ModelGroup> groupCatalogue(List<ModelDescriptor> available) {
  final byVariant = <String, List<ModelDescriptor>>{};
  for (final d in available) {
    byVariant.putIfAbsent(d.variant, () => []).add(d);
  }
  final groups = [
    for (final sizes in byVariant.values)
      ModelGroup(sizes..sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes))),
  ];
  groups.sort((a, b) => a.first.sizeBytes.compareTo(b.first.sizeBytes));
  return groups;
}

String formatBytes(int bytes) {
  if (bytes >= 1000000000) return '${(bytes / 1e9).toStringAsFixed(1)} GB';
  return '${(bytes / 1e6).round()} MB';
}

String formatParameters(int parameters) => parameters >= 1000000000
    ? '${(parameters / 1e9).toStringAsFixed(1)}B parameters'
    : '${(parameters / 1e6).round()}M parameters';

String formatLanguages(List<String> languages) {
  if (languages.length > 4) return '${languages.length} languages';
  return languages.map(languageName).join(', ');
}

/// `en` as English, `en-US` as English (US).
String languageName(String code) {
  final [base, ...region] = code.split('-');
  final name = _languageNames[base] ?? base.toUpperCase();
  return region.isEmpty ? name : '$name (${region.join('-')})';
}

/// The languages of the models in the catalogue. Codes alone mislead: `uk`
/// is Ukrainian.
const _languageNames = {
  'ab': 'Abkhaz',
  'af': 'Afrikaans',
  'am': 'Amharic',
  'ar': 'Arabic',
  'as': 'Assamese',
  'az': 'Azerbaijani',
  'ba': 'Bashkir',
  'be': 'Belarusian',
  'bg': 'Bulgarian',
  'bn': 'Bengali',
  'bo': 'Tibetan',
  'br': 'Breton',
  'bs': 'Bosnian',
  'ca': 'Catalan',
  'ceb': 'Cebuano',
  'cs': 'Czech',
  'cy': 'Welsh',
  'da': 'Danish',
  'de': 'German',
  'el': 'Greek',
  'en': 'English',
  'eo': 'Esperanto',
  'es': 'Spanish',
  'et': 'Estonian',
  'eu': 'Basque',
  'fa': 'Persian',
  'fi': 'Finnish',
  'fil': 'Filipino',
  'fo': 'Faroese',
  'fr': 'French',
  'ga': 'Irish',
  'gl': 'Galician',
  'gn': 'Guarani',
  'gu': 'Gujarati',
  'gv': 'Manx',
  'ha': 'Hausa',
  'haw': 'Hawaiian',
  'he': 'Hebrew',
  'hi': 'Hindi',
  'hr': 'Croatian',
  'ht': 'Haitian Creole',
  'hu': 'Hungarian',
  'hy': 'Armenian',
  'ia': 'Interlingua',
  'id': 'Indonesian',
  'is': 'Icelandic',
  'it': 'Italian',
  'iw': 'Hebrew',
  'ja': 'Japanese',
  'jw': 'Javanese',
  'ka': 'Georgian',
  'kk': 'Kazakh',
  'km': 'Khmer',
  'kn': 'Kannada',
  'ko': 'Korean',
  'ky': 'Kyrgyz',
  'la': 'Latin',
  'lb': 'Luxembourgish',
  'ln': 'Lingala',
  'lo': 'Lao',
  'lt': 'Lithuanian',
  'lv': 'Latvian',
  'mg': 'Malagasy',
  'mi': 'Maori',
  'mk': 'Macedonian',
  'ml': 'Malayalam',
  'mn': 'Mongolian',
  'mr': 'Marathi',
  'ms': 'Malay',
  'mt': 'Maltese',
  'my': 'Burmese',
  'nb': 'Norwegian Bokmål',
  'ne': 'Nepali',
  'nl': 'Dutch',
  'nn': 'Norwegian Nynorsk',
  'no': 'Norwegian',
  'oc': 'Occitan',
  'pa': 'Punjabi',
  'pl': 'Polish',
  'ps': 'Pashto',
  'pt': 'Portuguese',
  'ro': 'Romanian',
  'ru': 'Russian',
  'sa': 'Sanskrit',
  'sco': 'Scots',
  'sd': 'Sindhi',
  'si': 'Sinhala',
  'sk': 'Slovak',
  'sl': 'Slovenian',
  'sn': 'Shona',
  'so': 'Somali',
  'sq': 'Albanian',
  'sr': 'Serbian',
  'su': 'Sundanese',
  'sv': 'Swedish',
  'sw': 'Swahili',
  'ta': 'Tamil',
  'te': 'Telugu',
  'tg': 'Tajik',
  'th': 'Thai',
  'tk': 'Turkmen',
  'tl': 'Tagalog',
  'tr': 'Turkish',
  'tt': 'Tatar',
  'uk': 'Ukrainian',
  'ur': 'Urdu',
  'uz': 'Uzbek',
  'vi': 'Vietnamese',
  'war': 'Waray',
  'yi': 'Yiddish',
  'yo': 'Yoruba',
  'yue': 'Cantonese',
  'zh': 'Chinese',
};

/// Remembers the chosen model and language across launches.
abstract final class Choices {
  static Future<File> _file(String name) async =>
      File('${(await getApplicationSupportDirectory()).path}/$name');

  static Future<String?> _load(String name) async {
    try {
      final value = (await (await _file(name)).readAsString()).trim();
      return value.isEmpty ? null : value;
    } on FileSystemException {
      return null;
    }
  }

  static Future<ModelId?> loadModel() async {
    final value = await _load('model_choice');
    return value == null ? null : ModelId(value);
  }

  static Future<void> saveModel(ModelId id) async =>
      (await _file('model_choice')).writeAsString(id.value);

  /// Null when the choice is left to the model.
  static Future<String?> loadLanguage() => _load('language_choice');

  static Future<void> saveLanguage(String? code) async =>
      (await _file('language_choice')).writeAsString(code ?? '');
}
