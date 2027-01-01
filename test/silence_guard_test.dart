import 'package:flutter_test/flutter_test.dart';
import 'package:transcribe_cpp/src/silence_guard.dart';
import 'package:transcribe_cpp/src/transcript.dart';

bool _silent(int ms, List<double> noSpeech) => SilenceGuard.isSilence(
  clip: Duration(milliseconds: ms),
  noSpeech: noSpeech,
);

void main() {
  group('SilenceGuard', () {
    test('a short clip Whisper rates as no speech is silence', () {
      expect(_silent(930, [0.86]), isTrue); // came back as "Thank you."
    });

    test('a real one-word answer is kept', () {
      expect(_silent(1120, [0.61]), isFalse); // the highest one measured
      expect(_silent(960, [0.70]), isFalse);
    });

    test('a longer sentence is kept however noisy the room', () {
      expect(_silent(1500, [0.84]), isFalse);
      expect(_silent(6400, [0.84]), isFalse);
    });

    test('speech in any window keeps the clip', () {
      expect(_silent(1400, [0.9, 0.1]), isFalse);
      expect(_silent(1400, [0.9, 0.8]), isTrue);
    });

    test('other model families report nothing and are left alone', () {
      expect(_silent(500, []), isFalse);
    });
  });

  test('withoutText drops the words and keeps the run facts', () {
    const heard = Transcript(
      text: 'Thank you.',
      segments: [Segment(startMs: 0, endMs: 600, text: 'Thank you.')],
      words: [Word(startMs: 0, endMs: 300, text: 'Thank', segmentIndex: 0)],
      tokens: [],
      detectedLanguage: 'en',
      wasTruncated: true,
    );
    final silent = heard.withoutText();
    expect(silent.isEmpty, isTrue);
    expect(silent.segments, isEmpty);
    expect(silent.words, isEmpty);
    expect(silent.detectedLanguage, 'en');
    expect(silent.wasTruncated, isTrue);
  });
}
