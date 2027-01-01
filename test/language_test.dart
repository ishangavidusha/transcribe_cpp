import 'package:flutter_test/flutter_test.dart';
import 'package:transcribe_cpp/src/language.dart';

void main() {
  const whisper = ['en', 'es', 'zh', 'haw', 'yue'];
  const regional = ['en-US', 'en-GB', 'es-US', 'es-ES'];

  test('null and auto leave it to the model', () {
    expect(resolveLanguage(null, whisper), isNull);
    expect(resolveLanguage('auto', whisper), isNull);
    expect(resolveLanguage('Auto', const []), isNull);
  });

  test('an advertised code is passed on in the spelling advertised', () {
    expect(resolveLanguage('en', whisper), 'en');
    expect(resolveLanguage('EN', whisper), 'en');
    expect(resolveLanguage('haw', whisper), 'haw');
    expect(resolveLanguage('es-es', regional), 'es-ES');
    expect(resolveLanguage('es_ES', regional), 'es-ES');
  });

  test('a region the model does not list falls back to its language', () {
    expect(resolveLanguage('en-US', whisper), 'en');
    expect(resolveLanguage('zh_Hant_TW', whisper), 'zh');
  });

  test('a bare language takes the first region listed', () {
    expect(resolveLanguage('es', regional), 'es-US');
  });

  test('one region never stands in for another', () {
    expect(() => resolveLanguage('es-MX', regional), throwsArgumentError);
  });

  test('a language the model lacks throws, naming what it has', () {
    expect(
      () => resolveLanguage('fr', whisper),
      throwsA(
        isA<ArgumentError>().having(
          (e) => '${e.message}',
          'message',
          contains('en, es, zh'),
        ),
      ),
    );
    // A prefix is not a match: Hawaiian is not Hausa.
    expect(() => resolveLanguage('ha', whisper), throwsArgumentError);
    expect(() => resolveLanguage('', whisper), throwsArgumentError);
  });

  test('a model that advertises nothing gets the request as is', () {
    expect(resolveLanguage('en-US', const []), 'en-US');
  });
}
