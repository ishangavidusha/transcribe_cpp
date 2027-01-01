/// Whether Whisper's own numbers say a short clip held no speech.
///
/// Given a clip with nobody talking, Whisper does not return nothing: it
/// writes a stock phrase, most often "Thank you.". The engine's no-speech gate
/// misses these because it also requires low confidence in the words, and
/// Whisper is confident about them (average log-probability around -0.8,
/// against the gate's -1.0). So on a short clip the no-speech probability
/// decides alone.
///
/// Measured on whisper-tiny, base and small Q8_0, about 1,800 utterances each: a
/// conversation, three podcasts and an earnings call, two of the podcasts again
/// with café noise at 5 and 0 dB, and one-word answers synthesised in ten
/// languages. Of the short clips where Whisper wrote something and a second
/// model heard nothing, this empties 24 of 31 on tiny, 18 of 29 on base and 26
/// of 36 on small, and no word Whisper had got right.
///
/// - [noSpeechThreshold] 0.6, Whisper's published value, would empty a few more
///   (25, 22 and 29), but a real "네" reached 0.61 on tiny. It also does worse
///   on speech cut into 1.0 and 1.5 s pieces, often mid-word: of the pieces
///   both models read alike it empties 38 of 598 on tiny, 9 of 661 on base and
///   35 of 742 on small, against 10, 2 and 6 at 0.7. Losing a real word is the
///   worse mistake.
/// - [maxClip] protects longer speech in loud noise: on base, a threshold of
///   0.6 without it also removed clips of 2 to 6 s that were partly right.
/// - Confidence does not separate the two. On base, an average log-probability
///   under -0.7 flagged 48 of 749 real utterances, and dropping whatever used
///   up the temperature fallback lost 6.
abstract final class SilenceGuard {
  static const noSpeechThreshold = 0.7;
  static const maxClip = Duration(milliseconds: 1500);

  /// [noSpeech] is the no-speech probability of each window Whisper decoded,
  /// and is empty for every other family, which this leaves alone.
  static bool isSilence({
    required Duration clip,
    required List<double> noSpeech,
  }) =>
      clip < maxClip &&
      noSpeech.isNotEmpty &&
      noSpeech.every((p) => p > noSpeechThreshold);
}
